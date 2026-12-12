package com.heroes.gpt.ui.chat

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.heroes.gpt.R
import com.heroes.gpt.core.ErrorMapper
import com.heroes.gpt.core.NetworkModule
import com.heroes.gpt.data.ApiSettings
import com.heroes.gpt.data.ChatRepository
import com.heroes.gpt.data.SettingsRepository
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout

data class ChatUiState(
    val messages: List<ChatMessage> = emptyList(),
    val input: String = "",
    val isGenerating: Boolean = false,
    val errorMessage: String? = null,
    val showSettings: Boolean = false,
    val settingsError: String? = null,
    val settings: ApiSettings = ApiSettings()
)

class ChatViewModel(application: Application) : AndroidViewModel(application) {

    private val settingsRepository = SettingsRepository(application)
    private val repository = ChatRepository(NetworkModule.okHttpClient, settingsRepository)

    private val _uiState = MutableStateFlow(ChatUiState())
    val uiState: StateFlow<ChatUiState> = _uiState.asStateFlow()

    private var generationJob: Job? = null

    init {
        viewModelScope.launch {
            settingsRepository.settings.collect { saved ->
                _uiState.update { it.copy(settings = saved) }
            }
        }
    }

    fun onInputChange(value: String) {
        _uiState.update { it.copy(input = value) }
    }

    fun send() = startUserMessage(_uiState.value.input)

    fun sendSuggestion(text: String) = startUserMessage(text)

    private fun startUserMessage(raw: String) {
        val state = _uiState.value
        val text = raw.trim()
        if (text.isBlank() || state.isGenerating) return

        val userMessage = ChatMessage(role = Role.USER, content = text)
        val history = state.messages + userMessage
        _uiState.update {
            it.copy(messages = history, input = "", errorMessage = null)
        }
        startGeneration(history)
    }

    fun retryLastUserMessage() {
        val state = _uiState.value
        if (state.isGenerating) return
        val lastUserIndex = state.messages.indexOfLast { it.role == Role.USER }
        if (lastUserIndex < 0) return
        val history = state.messages.take(lastUserIndex + 1)
        _uiState.update { it.copy(messages = history, errorMessage = null) }
        startGeneration(history)
    }

    private fun startGeneration(history: List<ChatMessage>) {
        val placeholder = ChatMessage(role = Role.ASSISTANT, content = "")
        _uiState.update {
            it.copy(messages = it.messages + placeholder, isGenerating = true, errorMessage = null)
        }

        generationJob = viewModelScope.launch {
            try {
                withTimeout(120_000L) {
                    repository.streamChat(history).collect { delta ->
                        _uiState.update { state ->
                            state.copy(
                                messages = state.messages.map { message ->
                                    if (message.id == placeholder.id) {
                                        message.copy(content = message.content + delta)
                                    } else message
                                }
                            )
                        }
                    }
                }
                _uiState.update { it.copy(isGenerating = false) }
            } catch (e: TimeoutCancellationException) {
                // Never leave an endless spinner or an empty bubble behind.
                _uiState.update { state ->
                    state.copy(
                        isGenerating = false,
                        errorMessage = getApplication<Application>().getString(R.string.error_timeout),
                        messages = state.messages.flatMap { message ->
                            if (message.id == placeholder.id && message.content.isBlank()) {
                                emptyList()
                            } else if (message.id == placeholder.id) {
                                listOf(message.copy(isError = true))
                            } else {
                                listOf(message)
                            }
                        }
                    )
                }
            } catch (e: CancellationException) {
                // User pressed Stop: keep partial text, drop the empty placeholder.
                _uiState.update { state ->
                    state.copy(
                        isGenerating = false,
                        messages = state.messages.filterNot {
                            it.id == placeholder.id && it.content.isBlank()
                        }
                    )
                }
                throw e
            } catch (e: Exception) {
                val mapped = ErrorMapper.fromThrowable(e)
                val text = getApplication<Application>().getString(mapped.messageRes)
                _uiState.update { state ->
                    state.copy(
                        isGenerating = false,
                        errorMessage = text,
                        messages = state.messages.flatMap { message ->
                            if (message.id == placeholder.id && message.content.isBlank()) {
                                emptyList()
                            } else if (message.id == placeholder.id) {
                                listOf(message.copy(isError = true))
                            } else {
                                listOf(message)
                            }
                        }
                    )
                }
            }
        }
    }

    fun stopGeneration() {
        generationJob?.cancel()
    }

    fun clearChat() {
        generationJob?.cancel()
        _uiState.update {
            it.copy(messages = emptyList(), errorMessage = null, isGenerating = false)
        }
    }

    fun onSettingsVisibility(show: Boolean) {
        _uiState.update { it.copy(showSettings = show, settingsError = null) }
    }

    fun saveSettings(apiKey: String, baseUrl: String, model: String) {
        viewModelScope.launch {
            try {
                settingsRepository.save(ApiSettings(apiKey, baseUrl, model))
                _uiState.update {
                    it.copy(showSettings = false, settingsError = null, errorMessage = null)
                }
            } catch (e: IllegalArgumentException) {
                _uiState.update {
                    it.copy(
                        settingsError = getApplication<Application>()
                            .getString(R.string.error_settings_invalid_url)
                    )
                }
            } catch (e: Exception) {
                _uiState.update {
                    it.copy(
                        settingsError = getApplication<Application>()
                            .getString(R.string.error_settings_save_failed)
                    )
                }
            }
        }
    }
}