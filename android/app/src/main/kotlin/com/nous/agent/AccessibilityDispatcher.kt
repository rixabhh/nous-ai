package com.nous.agent

internal class AccessibilityDispatcher(private val safetyGate: AutomationSafetyGate) {
    fun access(
        runId: String?,
        operation: String?,
        arguments: Map<String, Any?>?,
        userApproved: Boolean,
    ): Map<String, Any?> {
        val service = NousAccessibilityRegistry.service()
            ?: return failure("SETUP_REQUIRED", "Turn on Nous device control in Android Accessibility settings.")
        val displayId = (arguments?.get("displayId") as? Number)?.toInt() ?: 0
        val snapshot = service.semanticSnapshot(displayId)
        if (snapshot["available"] != true) return failure(
            snapshot["code"] as? String ?: "UNAVAILABLE",
            snapshot["message"] as? String ?: "Android screen access is unavailable.",
        )
        val packageName = snapshot["packageName"] as? String
            ?: return failure("TARGET_REQUIRED", "The foreground app could not be verified.")
        val risk = if (operation == "snapshot") AutomationRisk.OBSERVE else AutomationRisk.INTERACT
        val decision = safetyGate.authorizeAction(
            runId = runId,
            riskName = risk.wireName,
            targetPackage = packageName,
            declaredSensitive = false,
            userApproved = userApproved,
        )
        if (decision["allowed"] != true) return decision + emptySnapshot()
        if (operation == "snapshot") return decision + snapshot

        val previousUiVersion = service.uiVersion()
        val action = service.perform(operation, arguments.orEmpty(), displayId)
        if (action["ok"] != true) {
            return decision + failure(
                action["code"] as? String ?: "ACTION_FAILED",
                action["message"] as? String ?: "The screen action failed.",
            )
        }
        service.awaitUiChange(previousUiVersion)
        return decision + service.semanticSnapshot(displayId) + mapOf(
            "code" to "ACTION_COMPLETED",
            "message" to (action["message"] ?: "Completed the screen action."),
        )
    }

    private fun failure(code: String, message: String) = mapOf(
        "allowed" to false,
        "code" to code,
        "message" to message,
        "stopped" to false,
        "runId" to null,
        "remainingActions" to null,
        "deadlineEpochMs" to null,
    ) + emptySnapshot()

    private fun emptySnapshot() = mapOf(
        "packageName" to null,
        "windowTitle" to null,
        "displayId" to 0,
        "nodes" to emptyList<Map<String, Any>>(),
        "truncated" to false,
    )
}
