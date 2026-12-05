package com.nous.agent

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class IntentRequestValidatorTest {
    @Test
    fun `common calculator alias follows the device manufacturer`() {
        assertEquals(
            "com.sec.android.app.popupcalculator",
            commonAppPackage("calculator", "samsung"),
        )
        assertEquals(
            "com.google.android.calculator",
            commonAppPackage("calculator", "Google"),
        )
    }

    @Test
    fun `accepts package scoped broadcasts with bounded text extras`() {
        val packageName = IntentRequestValidator.requirePackage("com.example.automation")
        assertEquals(
            "com.example.automation.RUN",
            IntentRequestValidator.requireAction("com.example.automation.RUN", packageName),
        )
        assertEquals(
            mapOf("task" to "morning"),
            IntentRequestValidator.stringExtras(mapOf("task" to "morning")),
        )
    }

    @Test
    fun `rejects system broadcasts and oversized values`() {
        assertThrows(IllegalArgumentException::class.java) {
            IntentRequestValidator.requireAction("android.intent.action.REBOOT", "com.example.automation")
        }
        assertThrows(IllegalArgumentException::class.java) {
            IntentRequestValidator.stringExtras(mapOf("value" to "x".repeat(501)))
        }
        assertThrows(IllegalArgumentException::class.java) {
            IntentRequestValidator.requireInt(7.5, "Hour", 0..23)
        }
    }
}
