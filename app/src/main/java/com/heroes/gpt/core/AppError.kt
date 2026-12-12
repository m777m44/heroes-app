package com.heroes.gpt.core

import androidx.annotation.StringRes
import com.heroes.gpt.R
import org.json.JSONException
import java.io.IOException
import java.net.ConnectException
import java.net.SocketTimeoutException
import java.net.UnknownHostException

class AppException(
    @StringRes val messageRes: Int,
    val retryable: Boolean,
    val httpCode: Int? = null
) : Exception("AppException(httpCode=$httpCode, retryable=$retryable)")

object ErrorMapper {

    fun fromHttp(code: Int): AppException = when (code) {
        401, 403 -> AppException(R.string.error_invalid_key, retryable = false, httpCode = code)
        404 -> AppException(R.string.error_model_not_found, retryable = false, httpCode = code)
        408 -> AppException(R.string.error_timeout, retryable = true, httpCode = code)
        429 -> AppException(R.string.error_rate_limit, retryable = true, httpCode = code)
        500, 502, 503, 504 ->
            AppException(R.string.error_server, retryable = true, httpCode = code)
        else -> AppException(R.string.error_generic, retryable = false, httpCode = code)
    }

    fun fromThrowable(throwable: Throwable): AppException = when (throwable) {
        is AppException -> throwable
        is SocketTimeoutException -> AppException(R.string.error_timeout, retryable = true)
        is UnknownHostException, is ConnectException ->
            AppException(R.string.error_network, retryable = true)
        is JSONException -> AppException(R.string.error_parse, retryable = false)
        is IOException -> AppException(R.string.error_network, retryable = true)
        else -> AppException(R.string.error_generic, retryable = false)
    }
}