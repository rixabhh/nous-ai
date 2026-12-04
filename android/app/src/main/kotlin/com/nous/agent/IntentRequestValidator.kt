package com.nous.agent

internal object IntentRequestValidator {
    private val packageName = Regex("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")
    private val actionName = Regex("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")
    private val extraName = Regex("[A-Za-z][A-Za-z0-9_.-]{0,63}")

    fun requirePackage(value: String?): String = value?.trim().orEmpty().also {
        require(it.length <= 255 && packageName.matches(it)) { "A valid target package is required." }
    }

    fun requireAction(value: String?, targetPackage: String): String = value?.trim().orEmpty().also {
        require(it.length <= 255 && actionName.matches(it) && it.startsWith("$targetPackage.")) {
            "Broadcast actions must use the target package namespace."
        }
    }

    fun requireText(value: Any?, name: String, maxLength: Int = 1_000): String =
        (value as? String)?.trim().orEmpty().also {
            require(it.isNotEmpty() && it.length <= maxLength) { "$name is required and must be at most $maxLength characters." }
        }

    fun optionalText(value: Any?, name: String, maxLength: Int = 1_000): String? {
        if (value == null) return null
        return (value as? String)?.trim()?.also {
            require(it.length <= maxLength) { "$name must be at most $maxLength characters." }
        }
    }

    fun requireInt(value: Any?, name: String, range: IntRange): Int {
        val number = value as? Number
        val doubleValue = number?.toDouble()
        val longValue = number?.toLong()
        require(
            doubleValue != null &&
                doubleValue.isFinite() &&
                longValue != null &&
                doubleValue == longValue.toDouble() &&
                longValue in range.first.toLong()..range.last.toLong(),
        ) { "$name must be between ${range.first} and ${range.last}." }
        return longValue.toInt()
    }

    fun stringExtras(value: Any?): Map<String, String> {
        if (value == null) return emptyMap()
        val raw = value as? Map<*, *> ?: throw IllegalArgumentException("Broadcast extras must be text values.")
        require(raw.size <= 10) { "Broadcasts support at most 10 extras." }
        var totalLength = 0
        return raw.map { (key, item) ->
            val name = key as? String
            val text = item as? String
            require(name != null && extraName.matches(name) && text != null && text.length <= 500) {
                "Broadcast extras must use short text keys and values."
            }
            totalLength += name.length + text.length
            require(totalLength <= 2_000) { "Broadcast extras are too large." }
            name to text
        }.toMap()
    }
}
