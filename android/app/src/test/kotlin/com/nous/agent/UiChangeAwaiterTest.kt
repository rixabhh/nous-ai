package com.nous.agent

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class UiChangeAwaiterTest {
    @Test
    fun `returns when the UI changes after the captured version`() {
        val awaiter = UiChangeAwaiter()
        val before = awaiter.version()

        awaiter.markChanged()

        assertTrue(awaiter.awaitAfter(before, 100L))
    }

    @Test
    fun `times out when no UI change arrives`() {
        val awaiter = UiChangeAwaiter()

        assertFalse(awaiter.awaitAfter(awaiter.version(), 1L))
    }
}
