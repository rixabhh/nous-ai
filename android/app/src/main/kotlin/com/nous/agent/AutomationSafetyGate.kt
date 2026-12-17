package com.nous.agent

internal enum class AutomationRisk(val wireName: String) {
    OBSERVE("observe"),
    INTERACT("interact"),
    HIGH_IMPACT("highImpact");

    companion object {
        fun fromWireName(value: String?): AutomationRisk? = entries.firstOrNull { it.wireName == value }
    }
}

internal object SensitiveAppPolicy {
    private val exactPackages = setOf(
        "com.azure.authenticator",
        "com.google.android.apps.authenticator2",
        "com.google.android.apps.walletnfcrel",
        "com.lastpass.lpandroid",
        "com.onepassword.android",
        "com.authy.authy",
        "com.bitwarden",
        "com.x8bit.bitwarden",
        "org.keepassdx",
    )
    private val sensitiveSegments = setOf(
        "authenticator",
        "bank",
        "banking",
        "bitwarden",
        "crypto",
        "finance",
        "keepass",
        "lastpass",
        "onepassword",
        "password",
        "payment",
        "vault",
        "wallet",
    )

    fun isSensitive(packageName: String): Boolean {
        val normalized = packageName.trim().lowercase()
        return normalized in exactPackages || normalized.split('.').any(sensitiveSegments::contains)
    }
}

internal class AutomationSafetyGate(
    private val isDeviceLocked: () -> Boolean,
    private val isSensitiveTarget: (String) -> Boolean = SensitiveAppPolicy::isSensitive,
    private val nowMs: () -> Long = System::currentTimeMillis,
) {
    private data class ActiveRun(
        val id: String,
        val actionLimit: Int,
        val deadlineEpochMs: Long,
        var actionsUsed: Int = 0,
    )

    private var activeRun: ActiveRun? = null
    private var emergencyStopped = false
    private var stopReason: String? = null

    @Synchronized
    fun beginRun(runId: String?, requestedActionLimit: Int?, requestedDurationMs: Long?): Map<String, Any?> {
        val id = runId?.trim().orEmpty()
        if (id.isEmpty() || id.length > MAX_RUN_ID_LENGTH) {
            return denied("INVALID_REQUEST", "A valid run ID is required.")
        }
        if (isDeviceLocked()) {
            return denied("DEVICE_LOCKED", "Unlock this device before Nous can control apps.")
        }

        val actionLimit = (requestedActionLimit ?: DEFAULT_ACTION_LIMIT).coerceIn(1, MAX_ACTION_LIMIT)
        val durationMs = (requestedDurationMs ?: DEFAULT_DURATION_MS).coerceIn(
            MIN_DURATION_MS,
            MAX_DURATION_MS,
        )
        activeRun = ActiveRun(
            id = id,
            actionLimit = actionLimit,
            deadlineEpochMs = nowMs() + durationMs,
        )
        emergencyStopped = false
        stopReason = null
        return allowed("RUN_STARTED", "Automation safety checks are active.")
    }

    @Synchronized
    fun authorizeAction(
        runId: String?,
        riskName: String?,
        targetPackage: String?,
        declaredSensitive: Boolean,
        userApproved: Boolean,
    ): Map<String, Any?> {
        val run = currentRun(runId) ?: return currentDenial(runId)
        val risk = AutomationRisk.fromWireName(riskName)
            ?: return denied("INVALID_RISK", "This action has no valid risk classification.")
        if (nowMs() >= run.deadlineEpochMs) {
            return stop("TIME_LIMIT", "The automation time limit was reached.")
        }
        if (run.actionsUsed >= run.actionLimit) {
            return stop("ACTION_LIMIT", "The automation action limit was reached.")
        }
        if (isDeviceLocked()) {
            return stop("DEVICE_LOCKED", "Automation stopped because the device is locked.")
        }

        val packageName = targetPackage?.trim().orEmpty()
        if (packageName.isEmpty()) {
            return denied("TARGET_REQUIRED", "The foreground app could not be verified.")
        }
        if (declaredSensitive || isSensitiveTarget(packageName)) {
            return denied("SENSITIVE_TARGET", "Nous cannot observe or control this sensitive app.")
        }
        if (risk == AutomationRisk.HIGH_IMPACT && !userApproved) {
            return denied("APPROVAL_REQUIRED", "Approve this high-impact action before it runs.")
        }

        run.actionsUsed++
        return allowed("ACTION_ALLOWED", "The action passed the native safety gate.")
    }

    @Synchronized
    fun finishRun(runId: String?): Map<String, Any?> {
        val run = activeRun ?: return denied("IDLE", "No automation is running.")
        if (run.id != runId?.trim()) return denied("RUN_MISMATCH", "The active run does not match.")
        activeRun = null
        emergencyStopped = false
        stopReason = null
        return denied("IDLE", "The automation run finished.")
    }

    @Synchronized
    fun emergencyStop(reason: String?): Map<String, Any?> = stop(
        "STOPPED",
        reason?.trim()?.takeIf(String::isNotEmpty)?.take(MAX_REASON_LENGTH)
            ?: "Automation was stopped by the user.",
    )

    @Synchronized
    fun status(): Map<String, Any?> {
        val run = activeRun
        if (emergencyStopped) return denied("STOPPED", stopReason ?: "Automation was stopped.", stopped = true)
        if (run == null) return denied("IDLE", "No automation is running.")
        if (nowMs() >= run.deadlineEpochMs) return stop("TIME_LIMIT", "The automation time limit was reached.")
        return allowed("ACTIVE", "Automation safety checks are active.")
    }

    private fun currentRun(runId: String?): ActiveRun? {
        if (emergencyStopped) return null
        val run = activeRun ?: return null
        return run.takeIf { it.id == runId?.trim() }
    }

    private fun currentDenial(runId: String?): Map<String, Any?> = when {
        emergencyStopped -> denied("STOPPED", stopReason ?: "Automation was stopped.", stopped = true)
        activeRun == null -> denied("IDLE", "No automation is running.")
        else -> denied("RUN_MISMATCH", "The active run does not match.")
    }

    private fun stop(code: String, message: String): Map<String, Any?> {
        activeRun = null
        emergencyStopped = true
        stopReason = message
        return denied(code, message, stopped = true)
    }

    private fun allowed(code: String, message: String): Map<String, Any?> = decision(
        allowed = true,
        code = code,
        message = message,
    )

    private fun denied(code: String, message: String, stopped: Boolean = emergencyStopped): Map<String, Any?> = decision(
        allowed = false,
        code = code,
        message = message,
        stopped = stopped,
    )

    private fun decision(
        allowed: Boolean,
        code: String,
        message: String,
        stopped: Boolean = emergencyStopped,
    ): Map<String, Any?> {
        val run = activeRun
        return mapOf(
            "allowed" to allowed,
            "code" to code,
            "message" to message,
            "stopped" to stopped,
            "runId" to run?.id,
            "remainingActions" to run?.let { (it.actionLimit - it.actionsUsed).coerceAtLeast(0) },
            "deadlineEpochMs" to run?.deadlineEpochMs,
        )
    }

    private companion object {
        const val DEFAULT_ACTION_LIMIT = 30
        const val MAX_ACTION_LIMIT = 100
        const val DEFAULT_DURATION_MS = 300_000L
        const val MIN_DURATION_MS = 1_000L
        const val MAX_DURATION_MS = 900_000L
        const val MAX_RUN_ID_LENGTH = 128
        const val MAX_REASON_LENGTH = 160
    }
}
