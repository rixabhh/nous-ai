package com.nous.agent

import android.content.Context
import android.os.PowerManager

/** Prevents timeout locking during a bounded visible-screen agent run. */
internal object AutomationWakeLease {
    private var wakeLock: PowerManager.WakeLock? = null

    @Synchronized
    @Suppress("DEPRECATION")
    fun acquire(context: Context, timeoutMs: Long) {
        release()
        wakeLock = context.getSystemService(PowerManager::class.java)
            // shortcut: this spans other apps; hidden-display runs will use a partial wake lock.
            .newWakeLock(PowerManager.SCREEN_DIM_WAKE_LOCK, "Nous::VisibleAgentRun")
            .apply { acquire(timeoutMs.coerceIn(1_000L, MAX_TIMEOUT_MS)) }
    }

    @Synchronized
    fun release() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
    }

    private const val MAX_TIMEOUT_MS = 15 * 60_000L
}
