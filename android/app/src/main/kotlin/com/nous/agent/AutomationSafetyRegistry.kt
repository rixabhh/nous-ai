package com.nous.agent

import android.app.KeyguardManager
import android.content.Context

internal object AutomationSafetyRegistry {
    @Volatile
    private var instance: AutomationSafetyGate? = null

    fun get(context: Context): AutomationSafetyGate = instance ?: synchronized(this) {
        instance ?: create(context.applicationContext).also { instance = it }
    }

    private fun create(context: Context) = AutomationSafetyGate(
        isDeviceLocked = { context.getSystemService(KeyguardManager::class.java).isDeviceLocked },
        isSensitiveTarget = SensitiveAppPolicy::isSensitive,
    )
}
