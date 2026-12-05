package com.nous.agent

import android.Manifest
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.provider.CalendarContract
import android.provider.CallLog
import android.provider.ContactsContract
import android.provider.MediaStore
import android.provider.Telephony

internal class ProviderAccessDispatcher(
    private val context: Context,
    private val safetyGate: AutomationSafetyGate,
) {
    fun access(
        runId: String?,
        operation: String?,
        arguments: Map<*, *>?,
        userApproved: Boolean,
    ): Map<String, Any?> {
        val spec = SPECS[operation] ?: return failure("INVALID_REQUEST", "That device-data action is not supported.")
        val missing = spec.permissions().filter {
            context.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isNotEmpty()) {
            return failure(
                code = "PERMISSION_REQUIRED",
                message = "Android permission is required before Nous can access this data.",
                permissions = missing,
            )
        }

        val decision = safetyGate.authorizeAction(
            runId = runId,
            riskName = spec.risk.wireName,
            targetPackage = spec.providerPackage,
            declaredSensitive = false,
            userApproved = userApproved,
        )
        if (decision["allowed"] != true) return decision + mapOf("rows" to emptyList<Map<String, Any?>>())

        return try {
            when (operation) {
                "listContacts" -> queryContacts(decision)
                "listCalendar" -> queryCalendar(decision, arguments.orEmpty())
                "listImages" -> queryImages(decision)
                "listCalls" -> queryCalls(decision)
                "listSms" -> querySms(decision)
                "addCalendarEvent" -> addCalendarEvent(decision, arguments.orEmpty())
                else -> failure("INVALID_REQUEST", "That device-data action is not supported.")
            }
        } catch (error: IllegalArgumentException) {
            failure("INVALID_REQUEST", error.message ?: "The device-data request is invalid.")
        } catch (_: SecurityException) {
            failure("NOT_ALLOWED", "Android did not allow this device-data action.")
        } catch (_: Exception) {
            failure("PROVIDER_ERROR", "The device data could not be accessed safely.")
        }
    }

    private fun queryContacts(decision: Map<String, Any?>) = query(
        decision,
        ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
        arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY,
            ContactsContract.CommonDataKinds.Phone.NUMBER,
        ),
        sortOrder = "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY} COLLATE NOCASE ASC",
    )

    private fun queryCalendar(decision: Map<String, Any?>, args: Map<*, *>): Map<String, Any?> {
        val now = System.currentTimeMillis()
        val start = optionalLong(args["startEpochMs"], now)
        val end = optionalLong(args["endEpochMs"], start + DEFAULT_CALENDAR_WINDOW_MS)
        require(end > start && end - start <= MAX_CALENDAR_WINDOW_MS) {
            "Calendar range must be positive and no longer than 90 days."
        }
        return query(
            decision,
            CalendarContract.Events.CONTENT_URI,
            arrayOf(
                CalendarContract.Events._ID,
                CalendarContract.Events.TITLE,
                CalendarContract.Events.DTSTART,
                CalendarContract.Events.DTEND,
                CalendarContract.Events.EVENT_LOCATION,
            ),
            selection = "${CalendarContract.Events.DTSTART} < ? AND (${CalendarContract.Events.DTEND} IS NULL OR ${CalendarContract.Events.DTEND} >= ?)",
            selectionArgs = arrayOf(end.toString(), start.toString()),
            sortOrder = "${CalendarContract.Events.DTSTART} ASC",
        )
    }

    private fun queryImages(decision: Map<String, Any?>) = query(
        decision,
        MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
        arrayOf(
            MediaStore.Images.Media._ID,
            MediaStore.Images.Media.DISPLAY_NAME,
            MediaStore.Images.Media.SIZE,
            MediaStore.Images.Media.DATE_ADDED,
        ),
        sortOrder = "${MediaStore.Images.Media.DATE_ADDED} DESC",
    )

    private fun queryCalls(decision: Map<String, Any?>) = query(
        decision,
        CallLog.Calls.CONTENT_URI,
        arrayOf(
            CallLog.Calls.NUMBER,
            CallLog.Calls.CACHED_NAME,
            CallLog.Calls.TYPE,
            CallLog.Calls.DATE,
            CallLog.Calls.DURATION,
        ),
        sortOrder = "${CallLog.Calls.DATE} DESC",
    )

    private fun querySms(decision: Map<String, Any?>) = query(
        decision,
        Telephony.Sms.Inbox.CONTENT_URI,
        arrayOf(
            Telephony.Sms.ADDRESS,
            Telephony.Sms.DATE,
            Telephony.Sms.BODY,
        ),
        sortOrder = "${Telephony.Sms.DATE} DESC",
    )

    private fun addCalendarEvent(
        decision: Map<String, Any?>,
        args: Map<*, *>,
    ): Map<String, Any?> {
        val calendarId = requireLong(args["calendarId"], "Calendar ID", 1..Long.MAX_VALUE)
        val title = requireText(args["title"], "Title", 200)
        val start = requireLong(args["startEpochMs"], "Start time", 0..MAX_EPOCH_MS)
        val end = requireLong(args["endEpochMs"], "End time", 1..MAX_EPOCH_MS)
        require(end > start && end - start <= MAX_EVENT_DURATION_MS) {
            "Event duration must be positive and no longer than 31 days."
        }
        val values = ContentValues().apply {
            put(CalendarContract.Events.CALENDAR_ID, calendarId)
            put(CalendarContract.Events.TITLE, title)
            put(CalendarContract.Events.DTSTART, start)
            put(CalendarContract.Events.DTEND, end)
            put(CalendarContract.Events.EVENT_TIMEZONE, java.util.TimeZone.getDefault().id)
            optionalText(args["location"], 300)?.let { put(CalendarContract.Events.EVENT_LOCATION, it) }
            optionalText(args["description"], 2_000)?.let { put(CalendarContract.Events.DESCRIPTION, it) }
        }
        val uri = context.contentResolver.insert(CalendarContract.Events.CONTENT_URI, values)
            ?: return failure("WRITE_FAILED", "Android did not create the calendar event.")
        return decision + mapOf(
            "code" to "WRITE_COMPLETE",
            "message" to "Created the approved calendar event.",
            "rows" to listOf(mapOf("id" to uri.lastPathSegment)),
        )
    }

    private fun query(
        decision: Map<String, Any?>,
        uri: android.net.Uri,
        projection: Array<String>,
        selection: String? = null,
        selectionArgs: Array<String>? = null,
        sortOrder: String,
    ): Map<String, Any?> {
        val rows = mutableListOf<Map<String, Any?>>()
        context.contentResolver.query(uri, projection, selection, selectionArgs, sortOrder)?.use { cursor ->
            while (cursor.moveToNext() && rows.size < MAX_ROWS) {
                rows += projection.associateWith { column ->
                    val index = cursor.getColumnIndexOrThrow(column)
                    when (cursor.getType(index)) {
                        android.database.Cursor.FIELD_TYPE_INTEGER -> cursor.getLong(index)
                        android.database.Cursor.FIELD_TYPE_FLOAT -> cursor.getDouble(index)
                        android.database.Cursor.FIELD_TYPE_STRING -> cursor.getString(index)?.take(MAX_TEXT_LENGTH)
                        else -> null
                    }
                }
            }
        }
        return decision + mapOf(
            "code" to "READ_COMPLETE",
            "message" to "Read ${rows.size} approved device record${if (rows.size == 1) "" else "s"}.",
            "rows" to rows,
        )
    }

    private fun requireLong(value: Any?, name: String, range: LongRange): Long {
        val number = value as? Number
        val doubleValue = number?.toDouble()
        val longValue = number?.toLong()
        require(
            doubleValue != null && doubleValue.isFinite() && longValue != null &&
                doubleValue == longValue.toDouble() && longValue in range,
        ) { "$name is invalid." }
        return longValue
    }

    private fun optionalLong(value: Any?, fallback: Long): Long =
        if (value == null) fallback else requireLong(value, "Time", 0..MAX_EPOCH_MS)

    private fun requireText(value: Any?, name: String, maxLength: Int): String =
        (value as? String)?.trim().orEmpty().also {
            require(it.isNotEmpty() && it.length <= maxLength) { "$name is required." }
        }

    private fun optionalText(value: Any?, maxLength: Int): String? =
        (value as? String)?.trim()?.takeIf(String::isNotEmpty)?.also {
            require(it.length <= maxLength) { "Text is too long." }
        }

    private fun failure(
        code: String,
        message: String,
        permissions: List<String> = emptyList(),
    ) = mapOf(
        "allowed" to false,
        "code" to code,
        "message" to message,
        "stopped" to false,
        "runId" to null,
        "remainingActions" to null,
        "deadlineEpochMs" to null,
        "permissions" to permissions,
        "rows" to emptyList<Map<String, Any?>>(),
    )

    private data class ProviderSpec(
        val providerPackage: String,
        val risk: AutomationRisk,
        val permissions: () -> List<String>,
    )

    private companion object {
        const val MAX_ROWS = 20
        const val MAX_TEXT_LENGTH = 1_000
        const val MAX_EPOCH_MS = 4_102_444_800_000L
        const val DEFAULT_CALENDAR_WINDOW_MS = 30L * 24 * 60 * 60 * 1_000
        const val MAX_CALENDAR_WINDOW_MS = 90L * 24 * 60 * 60 * 1_000
        const val MAX_EVENT_DURATION_MS = 31L * 24 * 60 * 60 * 1_000

        val SPECS = mapOf(
            "listContacts" to ProviderSpec(
                "com.android.providers.contacts",
                AutomationRisk.OBSERVE,
                { listOf(Manifest.permission.READ_CONTACTS) },
            ),
            "listCalendar" to ProviderSpec(
                "com.android.providers.calendar",
                AutomationRisk.OBSERVE,
                { listOf(Manifest.permission.READ_CALENDAR) },
            ),
            "listImages" to ProviderSpec(
                "com.android.providers.media",
                AutomationRisk.OBSERVE,
                {
                    listOf(
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            Manifest.permission.READ_MEDIA_IMAGES
                        } else {
                            Manifest.permission.READ_EXTERNAL_STORAGE
                        },
                    )
                },
            ),
            "listCalls" to ProviderSpec(
                "com.android.providers.contacts",
                AutomationRisk.OBSERVE,
                { listOf(Manifest.permission.READ_CALL_LOG) },
            ),
            "listSms" to ProviderSpec(
                "com.android.providers.telephony",
                AutomationRisk.OBSERVE,
                { listOf(Manifest.permission.READ_SMS) },
            ),
            "addCalendarEvent" to ProviderSpec(
                "com.android.providers.calendar",
                AutomationRisk.HIGH_IMPACT,
                { listOf(Manifest.permission.WRITE_CALENDAR) },
            ),
        )
    }
}
