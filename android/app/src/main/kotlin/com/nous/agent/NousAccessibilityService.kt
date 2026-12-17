package com.nous.agent

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.graphics.Rect
import android.os.Build
import android.os.Bundle
import android.view.Display
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.view.accessibility.AccessibilityWindowInfo
import java.util.ArrayDeque

class NousAccessibilityService : AccessibilityService() {
    private val uiChanges = UiChangeAwaiter()

    override fun onServiceConnected() = NousAccessibilityRegistry.attach(this)
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event != null) uiChanges.markChanged()
    }
    override fun onInterrupt() = Unit

    override fun onDestroy() {
        NousAccessibilityRegistry.detach(this)
        super.onDestroy()
    }

    internal fun semanticSnapshot(displayId: Int = Display.DEFAULT_DISPLAY): Map<String, Any?> {
        val roots = roots(displayId)
        if (roots.isEmpty()) return snapshotFailure("WINDOW_UNAVAILABLE", "The current screen is not available yet.")
        val packageName = roots.first().packageName?.toString().orEmpty()
        if (packageName.isBlank()) {
            roots.forEach(AccessibilityNodeInfo::recycle)
            return snapshotFailure("TARGET_REQUIRED", "The foreground app could not be verified.")
        }
        if (SensitiveAppPolicy.isSensitive(packageName)) {
            roots.forEach(AccessibilityNodeInfo::recycle)
            return snapshotFailure("SENSITIVE_TARGET", "Nous cannot read this sensitive app.", packageName)
        }

        val builder = SemanticSnapshotBuilder()
        var visited = 0
        roots.forEach { root ->
            val queue = ArrayDeque<AccessibilityNodeInfo>().apply { add(root) }
            while (queue.isNotEmpty()) {
                if (++visited > MAX_VISITED_NODES) {
                    builder.markTruncated()
                    queue.forEach(AccessibilityNodeInfo::recycle)
                    queue.clear()
                    break
                }
                val node = queue.removeFirst()
                val data = describe(node)
                val keepWalking = builder.add(data.label, data.viewId, data.role, data.bounds, data.actions)
                if (keepWalking) {
                    for (index in 0 until node.childCount) node.getChild(index)?.let(queue::addLast)
                }
                node.recycle()
                if (!keepWalking) {
                    queue.forEach(AccessibilityNodeInfo::recycle)
                    queue.clear()
                }
            }
        }

        return mapOf(
            "available" to true,
            "code" to "SNAPSHOT_READY",
            "message" to "Read the current Android screen.",
            "packageName" to packageName,
            "windowTitle" to windowTitle(displayId),
            "displayId" to displayId,
            "nodes" to builder.build(),
            "truncated" to builder.truncated,
        )
    }

    internal fun perform(operation: String?, arguments: Map<String, Any?>, displayId: Int): Map<String, Any?> {
        return when (operation) {
        "click" -> withTarget(arguments, displayId, "click") { node ->
            clickable(node)?.let { target ->
                try { target.performAction(AccessibilityNodeInfo.ACTION_CLICK) }
                finally { if (target !== node) target.recycle() }
            } ?: false
        }
        "setText" -> {
            val text = arguments["text"] as? String
                ?: return actionFailure("INVALID_REQUEST", "Text is required.")
            withTarget(arguments, displayId, "set text") { node ->
                if (node.isPassword) false else node.performAction(
                    AccessibilityNodeInfo.ACTION_SET_TEXT,
                    Bundle().apply { putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, text) },
                )
            }
        }
        "scroll" -> {
            val action = if (arguments["direction"] == "backward") {
                AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD
            } else {
                AccessibilityNodeInfo.ACTION_SCROLL_FORWARD
            }
            withTarget(arguments, displayId, "scroll") { it.performAction(action) }
        }
        "tap" -> {
            val x = (arguments["x"] as? Number)?.toFloat()
            val y = (arguments["y"] as? Number)?.toFloat()
            if (x == null || y == null || x < 0 || y < 0) {
                actionFailure("INVALID_REQUEST", "Valid tap coordinates are required.")
            } else {
                val path = Path().apply { moveTo(x, y) }
                val gesture = GestureDescription.Builder()
                    .addStroke(GestureDescription.StrokeDescription(path, 0, 50))
                    .apply { if (Build.VERSION.SDK_INT >= 30) setDisplayId(displayId) }
                    .build()
                if (dispatchGesture(gesture, null, null)) actionSuccess("Tapped the screen.")
                else actionFailure("ACTION_FAILED", "Android rejected the tap.")
            }
        }
        "press" -> {
            val action = when (arguments["key"]) {
                "back" -> GLOBAL_ACTION_BACK
                "home" -> GLOBAL_ACTION_HOME
                "recents" -> GLOBAL_ACTION_RECENTS
                "notifications" -> GLOBAL_ACTION_NOTIFICATIONS
                "quickSettings" -> GLOBAL_ACTION_QUICK_SETTINGS
                else -> return actionFailure("INVALID_REQUEST", "A supported navigation key is required.")
            }
            if (performGlobalAction(action)) actionSuccess("Pressed ${arguments["key"]}.")
            else actionFailure("ACTION_FAILED", "Android rejected the navigation action.")
        }
            else -> actionFailure("INVALID_REQUEST", "That screen action is not supported.")
        }
    }

    internal fun uiVersion(): Long = uiChanges.version()

    internal fun awaitUiChange(afterVersion: Long) {
        // shortcut: event delivery is the settle signal; add visual-diff settling for animated canvases.
        uiChanges.awaitAfter(afterVersion, 800L)
    }

    private fun withTarget(
        arguments: Map<String, Any?>,
        displayId: Int,
        verb: String,
        action: (AccessibilityNodeInfo) -> Boolean,
    ): Map<String, Any?> {
        val targetId = (arguments["targetId"] as? Number)?.toInt()
            ?: return actionFailure("INVALID_REQUEST", "A target ID is required.")
        val nodes = actionableNodes(displayId)
        val target = nodes.getOrNull(targetId - 1)
        if (target == null) {
            nodes.forEach(AccessibilityNodeInfo::recycle)
            return actionFailure("TARGET_MOVED", "The target moved. Read the screen again.")
        }
        val data = describe(target)
        val expectedLabel = (arguments["expectedLabel"] as? String)?.trim()
        val expectedViewId = (arguments["expectedViewId"] as? String)?.trim()
        val stillMatches = (expectedLabel.isNullOrEmpty() || expectedLabel == data.label) &&
            (expectedViewId.isNullOrEmpty() || expectedViewId == data.viewId)
        val ok = stillMatches && action(target)
        nodes.forEach(AccessibilityNodeInfo::recycle)
        return when {
            !stillMatches -> actionFailure("TARGET_MOVED", "The target changed. Read the screen again.")
            ok -> actionSuccess("Completed $verb on target $targetId.")
            else -> actionFailure("ACTION_FAILED", "Android could not $verb on target $targetId.")
        }
    }

    private fun actionableNodes(displayId: Int): List<AccessibilityNodeInfo> {
        val out = mutableListOf<AccessibilityNodeInfo>()
        roots(displayId).forEach { root ->
            val queue = ArrayDeque<AccessibilityNodeInfo>().apply { add(root) }
            while (queue.isNotEmpty() && out.size < MAX_ACTIONABLE_NODES) {
                val node = queue.removeFirst()
                val data = describe(node)
                if (data.label != null || data.viewId != null || data.actions.isNotEmpty()) {
                    out += AccessibilityNodeInfo.obtain(node)
                }
                for (index in 0 until node.childCount) node.getChild(index)?.let(queue::addLast)
                node.recycle()
            }
            queue.forEach(AccessibilityNodeInfo::recycle)
        }
        return out
    }

    private fun roots(displayId: Int): List<AccessibilityNodeInfo> {
        if (Build.VERSION.SDK_INT >= 30) {
            val displayWindows = windowsOnAllDisplays?.get(displayId).orEmpty()
                .filter { it.type == AccessibilityWindowInfo.TYPE_APPLICATION }
                .sortedByDescending { it.layer }
                .mapNotNull { it.root }
            if (displayWindows.isNotEmpty()) return displayWindows
        }
        return if (displayId == Display.DEFAULT_DISPLAY) listOfNotNull(rootInActiveWindow) else emptyList()
    }

    private fun windowTitle(displayId: Int): String? = if (Build.VERSION.SDK_INT >= 30) {
        windowsOnAllDisplays?.get(displayId).orEmpty()
            .filter { it.type == AccessibilityWindowInfo.TYPE_APPLICATION }
            .maxByOrNull { it.layer }
            ?.title
            ?.toString()
            ?.take(160)
    } else null

    private fun clickable(node: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        if (node.isClickable) return node
        var parent = node.parent
        repeat(4) {
            val current = parent ?: return null
            if (current.isClickable) return current
            parent = current.parent
            current.recycle()
        }
        parent?.recycle()
        return null
    }

    private fun describe(node: AccessibilityNodeInfo): NodeDescription {
        val rect = Rect().also(node::getBoundsInScreen)
        val label = normalize(node.text ?: node.contentDescription ?: node.hintText)
        val actions = buildList {
            if (node.isClickable) add("click")
            if (node.isEditable && !node.isPassword) add("setText")
            if (node.isScrollable) add("scroll")
            if (node.isCheckable) add(if (node.isChecked) "checked" else "check")
        }
        return NodeDescription(
            label = label,
            viewId = normalize(node.viewIdResourceName),
            role = node.className?.toString()?.substringAfterLast('.') ?: "View",
            bounds = listOf(rect.left, rect.top, rect.right, rect.bottom),
            actions = actions,
        )
    }

    private fun normalize(value: CharSequence?): String? = value?.toString()
        ?.replace(Regex("\\s+"), " ")
        ?.trim()
        ?.takeIf(String::isNotEmpty)
        ?.take(160)

    private fun actionSuccess(message: String) = mapOf("ok" to true, "message" to message)
    private fun actionFailure(code: String, message: String) = mapOf("ok" to false, "code" to code, "message" to message)

    private fun snapshotFailure(code: String, message: String, packageName: String? = null): Map<String, Any?> = mapOf(
        "available" to false,
        "code" to code,
        "message" to message,
        "packageName" to packageName,
        "windowTitle" to null,
        "displayId" to Display.DEFAULT_DISPLAY,
        "nodes" to emptyList<Map<String, Any>>(),
        "truncated" to false,
    )

    private data class NodeDescription(
        val label: String?,
        val viewId: String?,
        val role: String,
        val bounds: List<Int>,
        val actions: List<String>,
    )

    private companion object {
        const val MAX_VISITED_NODES = 512
        const val MAX_ACTIONABLE_NODES = 120
    }
}

internal class UiChangeAwaiter(private val nowMs: () -> Long = System::currentTimeMillis) {
    private val monitor = Object()
    private var version = 0L

    fun version(): Long = synchronized(monitor) { version }

    fun markChanged() = synchronized(monitor) {
        version += 1
        monitor.notifyAll()
    }

    fun awaitAfter(previousVersion: Long, timeoutMs: Long): Boolean = synchronized(monitor) {
        val deadline = nowMs() + timeoutMs
        while (version <= previousVersion) {
            val remainingMs = deadline - nowMs()
            if (remainingMs <= 0L) return false
            monitor.wait(remainingMs)
        }
        true
    }
}

internal object NousAccessibilityRegistry {
    @Volatile private var current: NousAccessibilityService? = null
    fun attach(value: NousAccessibilityService) { current = value }
    fun detach(value: NousAccessibilityService) { if (current === value) current = null }
    fun service(): NousAccessibilityService? = current
}
