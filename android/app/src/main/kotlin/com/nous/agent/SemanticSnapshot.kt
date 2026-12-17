package com.nous.agent

internal data class SemanticNodeRecord(
    val id: Int,
    val label: String?,
    val viewId: String?,
    val role: String,
    val bounds: List<Int>,
    val actions: List<String>,
) {
    fun toMap(): Map<String, Any> = buildMap {
        put("id", id)
        label?.let { put("label", it) }
        viewId?.let { put("viewId", it) }
        put("role", role)
        put("bounds", bounds)
        if (actions.isNotEmpty()) put("actions", actions)
    }
}

internal class SemanticSnapshotBuilder(private val maxNodes: Int = 120) {
    private val nodes = mutableListOf<SemanticNodeRecord>()
    var truncated = false
        private set

    fun add(
        label: CharSequence?,
        viewId: String?,
        role: String,
        bounds: List<Int>,
        actions: List<String>,
    ): Boolean {
        if (nodes.size >= maxNodes) {
            truncated = true
            return false
        }
        val cleanLabel = normalize(label?.toString())
        val cleanViewId = normalize(viewId)
        if (cleanLabel == null && cleanViewId == null && actions.isEmpty()) return true
        nodes += SemanticNodeRecord(
            id = nodes.size + 1,
            label = cleanLabel,
            viewId = cleanViewId,
            role = normalize(role, 80) ?: "View",
            bounds = bounds,
            actions = actions,
        )
        return true
    }

    fun build(): List<Map<String, Any>> = nodes.map(SemanticNodeRecord::toMap)

    fun markTruncated() {
        truncated = true
    }

    private fun normalize(value: String?, maxLength: Int = 160): String? = value
        ?.replace(Regex("\\s+"), " ")
        ?.trim()
        ?.takeIf(String::isNotEmpty)
        ?.take(maxLength)
}
