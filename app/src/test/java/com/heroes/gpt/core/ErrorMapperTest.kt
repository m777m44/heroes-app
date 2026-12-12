package com.heroes.gpt.core

import com.heroes.gpt.R
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.net.SocketTimeoutException
import java.net.UnknownHostException

class ErrorMapperTest {

    @Test
    fun `http 429 is retryable`() {
        val error = ErrorMapper.fromHttp(429)
        assertEquals(429, error.httpCode)
        assertTrue(error.retryable)
    }

    @Test
    fun `http 401 is not retryable`() {
        val error = ErrorMapper.fromHttp(401)
        assertEquals(401, error.httpCode)
        assertFalse(error.retryable)
    }

    @Test
    fun `http 500 is retryable`() {
        assertTrue(ErrorMapper.fromHttp(500).retryable)
    }

    @Test
    fun `timeout is retryable`() {
        assertTrue(ErrorMapper.fromThrowable(SocketTimeoutException()).retryable)
    }

    @Test
    fun `unknown host is retryable network error`() {
        val error = ErrorMapper.fromThrowable(UnknownHostException())
        assertTrue(error.retryable)
        assertEquals(R.string.error_network, error.messageRes)
    }
}