package com.nous.agent

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AutomationSafetyGateTest {
    @Test
    fun `sensitive apps are blocked before action consumption`() {
        val gate = AutomationSafetyGate(isDeviceLocked = { false })
        gate.beginRun("run-1", 2, 10_000)

        val blocked = gate.authorizeAction(
            runId = "run-1",
            riskName = "observe",
            targetPackage = "com.example.wallet",
            declaredSensitive = false,
            userApproved = false,
        )

        assertFalse(blocked["allowed"] as Boolean)
        assertEquals("SENSITIVE_TARGET", blocked["code"])
        assertEquals(2, blocked["remainingActions"])
    }

    @Test
    fun `high impact actions require approval and all runs stay bounded`() {
        var now = 1_000L
        val gate = AutomationSafetyGate(isDeviceLocked = { false }, nowMs = { now })
        val started = gate.beginRun("run-1", 99, 999_999)
        assertEquals(99, started["remainingActions"])
        assertEquals(901_000L, started["deadlineEpochMs"])

        val denied = gate.authorizeAction("run-1", "highImpact", "com.example.notes", false, false)
        assertEquals("APPROVAL_REQUIRED", denied["code"])
        assertEquals(99, denied["remainingActions"])

        val allowed = gate.authorizeAction("run-1", "highImpact", "com.example.notes", false, true)
        assertTrue(allowed["allowed"] as Boolean)
        assertEquals(98, allowed["remainingActions"])

        repeat(98) {
            assertTrue(gate.authorizeAction("run-1", "interact", "com.example.notes", false, false)["allowed"] as Boolean)
        }
        val actionBound = gate.authorizeAction("run-1", "observe", "com.example.notes", false, false)
        assertEquals("ACTION_LIMIT", actionBound["code"])
        assertTrue(actionBound["stopped"] as Boolean)

        gate.beginRun("run-2", 1, 999_999)
        now = 1_021_000L
        val expired = gate.status()
        assertEquals("TIME_LIMIT", expired["code"])
        assertTrue(expired["stopped"] as Boolean)
        assertNull(expired["runId"])
    }

    @Test
    fun `device lock and emergency stop fail closed`() {
        var locked = true
        val gate = AutomationSafetyGate(isDeviceLocked = { locked })
        assertEquals("DEVICE_LOCKED", gate.beginRun("run-1", 2, 10_000)["code"])

        locked = false
        gate.beginRun("run-1", 2, 10_000)
        val stopped = gate.emergencyStop("Stopped from Telegram")
        assertEquals("STOPPED", stopped["code"])
        assertTrue(stopped["stopped"] as Boolean)
        assertEquals("STOPPED", gate.authorizeAction("run-1", "observe", "com.example", false, false)["code"])
    }
}
