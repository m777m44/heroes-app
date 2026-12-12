package com.heroes.gpt.ui.chat

import java.util.UUID

enum class Role { USER, ASSISTANT }

data class ChatMessage(
    val id: String = UUID.randomUUID().toString(),
    val role: Role,
    val content: String,
    val isError: Boolean = false,
    val createdAtMillis: Long = System.currentTimeMillis()
)