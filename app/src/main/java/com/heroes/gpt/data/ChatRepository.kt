package com.heroes.gpt.data

import com.heroes.gpt.R
import com.heroes.gpt.core.AppException
import com.heroes.gpt.core.ErrorMapper
import com.heroes.gpt.ui.chat.ChatMessage
import com.heroes.gpt.ui.chat.Role
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import okhttp3.Call
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.io.IOException

private const val MAX_ATTEMPTS = 3
private val RETRYABLE_HTTP = setOf(408, 429, 500, 502, 503, 504)

class ChatRepository(
    private val client: OkHttpClient,
    private val settingsRepository: SettingsRepository
) {

    /**
     * Streams assistant deltas via an OpenAI-compatible SSE endpoint.
     * Retries only before the first byte; once streaming starts there is no retry,
     * so tokens are never duplicated.
     */
    fun streamChat(history: List<ChatMessage>): Flow<String> = callbackFlow {
        val config = settingsRepository.settings.first()
        if (config.apiKey.isBlank()) {
            close(AppException(R.string.error_config_missing, retryable = false))
            return@callbackFlow
        }

        val endpoint = normalizeEndpoint(config.baseUrl)
        val bodyJson = try {
            buildRequestBody(config.model, history)
        } catch (e: Exception) {
            close(ErrorMapper.fromThrowable(e))
            return@callbackFlow
        }

        val request = Request.Builder()
            .url(endpoint)
            .header("Authorization", "Bearer ${config.apiKey}")
            .header("Accept", "text/event-stream")
            .post(bodyJson.toRequestBody("application/json; charset=utf-8".toMediaType()))
            .build()

        var activeCall: Call? = null
        val job = launch(Dispatchers.IO) {
            var attempt = 0
            outer@ while (true) {
                attempt++
                val call = client.newCall(request)
                activeCall = call
                try {
                    val response = call.execute()
                    if (!response.isSuccessful) {
                        val code = response.code
                        response.close()
                        if (code in RETRYABLE_HTTP && attempt < MAX_ATTEMPTS) {
                            delay(backoff(attempt))
                            continue@outer
                        }
                        close(ErrorMapper.fromHttp(code))
                        return@launch
                    }

                    var failure: AppException? = null
                    response.use { resp ->
                        val source = resp.body?.source()
                        if (source == null) {
                            failure = AppException(R.string.error_parse, retryable = false, httpCode = resp.code)
                        } else {
                            while (true) {
                                val line = try {
                                    source.readUtf8Line()
                                } catch (e: IOException) {
                                    failure = ErrorMapper.fromThrowable(e)
                                    break
                                } ?: break

                                val trimmed = line.trim()
                                if (trimmed.isEmpty() || trimmed.startsWith(":") || trimmed.startsWith("event:")) {
                                    continue // keep-alive / SSE framing — fixes "streaming stopped"
                                }
                                val data = trimmed.removePrefix("data:").trim()
                                if (data == "[DONE]") break
                                if (data.isEmpty()) continue

                                try {
                                    val json = JSONObject(data)
                                    if (json.optJSONObject("error") != null) {
                                        failure = AppException(
                                            R.string.error_server,
                                            retryable = false,
                                            httpCode = resp.code
                                        )
                                        break
                                    }
                                    val first = json.optJSONArray("choices")?.optJSONObject(0) ?: continue
                                    val delta =
                                        (first.optJSONObject("delta")?.optString("content") ?: "")
                                            .ifBlank {
                                                first.optJSONObject("message")?.optString("content") ?: ""
                                            }
                                    if (delta.isNotEmpty() && trySend(delta).isFailure) break
                                } catch (e: JSONException) {
                                    continue // ignore one malformed chunk, keep streaming
                                }
                            }
                        }
                    }

                    val f = failure
                    if (f != null) close(f) else close()
                    break@outer
                } catch (e: CancellationException) {
                    call.cancel()
                    throw e
                } catch (e: IOException) {
                    if (attempt < MAX_ATTEMPTS) {
                        delay(backoff(attempt))
                        continue@outer
                    }
                    close(ErrorMapper.fromThrowable(e))
                    return@launch
                } catch (e: Exception) {
                    close(ErrorMapper.fromThrowable(e))
                    return@launch
                }
            }
        }

        awaitClose {
            activeCall?.cancel()
            job.cancel()
        }
    }

    private fun backoff(attempt: Int): Long =
        (600L shl (attempt - 1)).coerceAtMost(4_000L)

    private fun normalizeEndpoint(baseUrl: String): String {
        val base = baseUrl.trim().trimEnd('/')
        return when {
            base.endsWith("/chat/completions") -> base
            base.endsWith("/v1") -> "$base/chat/completions"
            else -> "$base/v1/chat/completions"
        }
    }

    private fun buildRequestBody(model: String, history: List<ChatMessage>): String {
        val messages = JSONArray().apply {
            history.forEach { message ->
                put(
                    JSONObject()
                        .put("role", if (message.role == Role.USER) "user" else "assistant")
                        .put("content", message.content)
                )
            }
        }
        return JSONObject()
            .put("model", model)
            .put("stream", true)
            .put("messages", messages)
            .toString()
    }
}