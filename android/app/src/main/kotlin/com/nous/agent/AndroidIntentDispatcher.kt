package com.nous.agent

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.AlarmClock
import android.provider.Settings

internal class AndroidIntentDispatcher(
    private val context: Context,
    private val safetyGate: AutomationSafetyGate,
) {
    fun execute(
        runId: String?,
        operation: String?,
        arguments: Map<*, *>?,
        userApproved: Boolean,
    ): Map<String, Any?> {
        val args = arguments.orEmpty()
        return try {
            val prepared = prepare(operation, args)
            val decision = safetyGate.authorizeAction(
                runId = runId,
                riskName = prepared.risk.wireName,
                targetPackage = prepared.targetPackage,
                declaredSensitive = false,
                userApproved = userApproved,
            )
            if (decision["allowed"] != true) return decision

            if (prepared.broadcast) {
                context.sendBroadcast(requireNotNull(prepared.intent))
            } else if (prepared.intentSender != null) {
                prepared.intentSender.sendIntent(context, 0, null, null, null)
            } else {
                context.startActivity(requireNotNull(prepared.intent).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
            decision + mapOf(
                "code" to "INTENT_STARTED",
                "message" to prepared.successMessage,
            )
        } catch (error: IllegalArgumentException) {
            failure("INVALID_REQUEST", error.message ?: "The Android action is invalid.")
        } catch (_: ActivityNotFoundException) {
            failure("NO_HANDLER", "No installed app can handle this action.")
        } catch (_: PackageManager.NameNotFoundException) {
            failure("NO_HANDLER", "That app is not installed on this device.")
        } catch (_: IntentSender.SendIntentException) {
            failure("NO_HANDLER", "Android could not start that app.")
        } catch (_: SecurityException) {
            failure("NOT_ALLOWED", "Android did not allow this action.")
        }
    }

    private fun prepare(operation: String?, args: Map<*, *>): PreparedIntent = when (operation) {
        "launchApp" -> {
            val appName = IntentRequestValidator.optionalText(args["appName"], "App name", 80)
            val packageName = if (appName == null) {
                IntentRequestValidator.requirePackage(args["packageName"] as? String)
            } else {
                commonAppPackage(appName, Build.MANUFACTURER)
            }
            val sender = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.getLaunchIntentSenderForPackage(packageName)
            } else {
                null
            }
            val fallback = if (sender == null) {
                context.packageManager.getLaunchIntentForPackage(packageName)
                    ?: Intent(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_LAUNCHER)
                        .setPackage(packageName)
            } else {
                null
            }
            PreparedIntent(
                fallback,
                packageName,
                AutomationRisk.INTERACT,
                "Opened the requested app.",
                intentSender = sender,
            )
        }
        "openLink" -> viewUri(
            uri = requireUri(args["uri"], setOf("http", "https")),
            message = "Opened the link.",
        )
        "composeEmail" -> {
            val target = IntentRequestValidator.requireText(args["target"], "Email address", 320)
            val intent = Intent(Intent.ACTION_SENDTO, Uri.fromParts("mailto", target, null)).apply {
                IntentRequestValidator.optionalText(args["subject"], "Subject")
                    ?.let { putExtra(Intent.EXTRA_SUBJECT, it) }
                IntentRequestValidator.optionalText(args["body"], "Body", 4_000)
                    ?.let { putExtra(Intent.EXTRA_TEXT, it) }
            }
            resolved(intent, AutomationRisk.INTERACT, "Opened an email draft.")
        }
        "composeSms" -> {
            val target = IntentRequestValidator.requireText(args["target"], "Phone number", 64)
            val intent = Intent(Intent.ACTION_SENDTO, Uri.fromParts("smsto", target, null)).apply {
                IntentRequestValidator.optionalText(args["body"], "Message", 2_000)
                    ?.let { putExtra("sms_body", it) }
            }
            resolved(intent, AutomationRisk.INTERACT, "Opened an SMS draft.")
        }
        "dial" -> {
            val target = IntentRequestValidator.requireText(args["target"], "Phone number", 64)
            resolved(
                Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", target, null)),
                AutomationRisk.INTERACT,
                "Opened the dialer without placing a call.",
            )
        }
        "openSettings" -> {
            val page = IntentRequestValidator.requireText(args["page"], "Settings page", 40)
            val action = SETTINGS_ACTIONS[page]
                ?: throw IllegalArgumentException("That settings page is not supported.")
            PreparedIntent(
                Intent(action),
                "com.android.settings",
                AutomationRisk.INTERACT,
                "Opened Android settings.",
            )
        }
        "setAlarm" -> {
            val hour = IntentRequestValidator.requireInt(args["hour"], "Hour", 0..23)
            val minutes = IntentRequestValidator.requireInt(args["minutes"], "Minutes", 0..59)
            val intent = Intent(AlarmClock.ACTION_SET_ALARM).apply {
                putExtra(AlarmClock.EXTRA_HOUR, hour)
                putExtra(AlarmClock.EXTRA_MINUTES, minutes)
                putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                IntentRequestValidator.optionalText(args["label"], "Alarm label", 160)
                    ?.let { putExtra(AlarmClock.EXTRA_MESSAGE, it) }
            }
            resolved(intent, AutomationRisk.HIGH_IMPACT, "Opened the alarm confirmation.")
        }
        "setTimer" -> {
            val seconds = IntentRequestValidator.requireInt(args["durationSeconds"], "Duration", 1..86_400)
            val intent = Intent(AlarmClock.ACTION_SET_TIMER).apply {
                putExtra(AlarmClock.EXTRA_LENGTH, seconds)
                putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                IntentRequestValidator.optionalText(args["label"], "Timer label", 160)
                    ?.let { putExtra(AlarmClock.EXTRA_MESSAGE, it) }
            }
            resolved(intent, AutomationRisk.HIGH_IMPACT, "Opened the timer confirmation.")
        }
        "openMap" -> {
            val query = IntentRequestValidator.requireText(args["query"], "Map query", 500)
            viewUri(Uri.parse("geo:0,0?q=${Uri.encode(query)}"), "Opened the map.")
        }
        "openMedia" -> viewUri(
            uri = requireUri(args["uri"], setOf("http", "https", "vnd.youtube")),
            message = "Opened the media link.",
        )
        "sendBroadcast" -> {
            val packageName = IntentRequestValidator.requirePackage(args["packageName"] as? String)
            val action = IntentRequestValidator.requireAction(args["action"] as? String, packageName)
            val intent = Intent(action).setPackage(packageName)
            IntentRequestValidator.stringExtras(args["extras"]).forEach(intent::putExtra)
            PreparedIntent(
                intent = intent,
                targetPackage = packageName,
                risk = AutomationRisk.HIGH_IMPACT,
                successMessage = "Sent the explicit app broadcast.",
                broadcast = true,
            )
        }
        else -> throw IllegalArgumentException("That Android action is not supported.")
    }

    private fun viewUri(uri: Uri, message: String): PreparedIntent = resolved(
        Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE),
        AutomationRisk.INTERACT,
        message,
    )

    private fun resolved(intent: Intent, risk: AutomationRisk, message: String): PreparedIntent {
        val target = intent.resolveActivity(context.packageManager)?.packageName
            ?: throw ActivityNotFoundException()
        return PreparedIntent(intent, target, risk, message)
    }

    private fun requireUri(value: Any?, schemes: Set<String>): Uri {
        val raw = IntentRequestValidator.requireText(value, "Link", 2_048)
        val uri = Uri.parse(raw)
        val scheme = uri.scheme?.lowercase()
        val hasTarget = if (scheme == "vnd.youtube") {
            !uri.schemeSpecificPart.isNullOrBlank()
        } else {
            !uri.host.isNullOrBlank()
        }
        require(scheme in schemes && hasTarget) {
            "This link type is not supported."
        }
        return uri
    }

    private fun failure(code: String, message: String) = mapOf(
        "allowed" to false,
        "code" to code,
        "message" to message,
        "stopped" to false,
        "runId" to null,
        "remainingActions" to null,
        "deadlineEpochMs" to null,
    )

    private data class PreparedIntent(
        val intent: Intent?,
        val targetPackage: String,
        val risk: AutomationRisk,
        val successMessage: String,
        val broadcast: Boolean = false,
        val intentSender: IntentSender? = null,
    )

    private companion object {
        val SETTINGS_ACTIONS = mapOf(
            "accessibility" to Settings.ACTION_ACCESSIBILITY_SETTINGS,
            "bluetooth" to Settings.ACTION_BLUETOOTH_SETTINGS,
            "display" to Settings.ACTION_DISPLAY_SETTINGS,
            "location" to Settings.ACTION_LOCATION_SOURCE_SETTINGS,
            "notifications" to Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS,
            "security" to Settings.ACTION_SECURITY_SETTINGS,
            "wifi" to Settings.ACTION_WIFI_SETTINGS,
            "wireless" to Settings.ACTION_WIRELESS_SETTINGS,
        )
    }
}

internal fun commonAppPackage(appName: String, manufacturer: String): String =
    when (appName.trim().lowercase()) {
        "calculator" -> if (manufacturer.contains("samsung", ignoreCase = true)) {
            "com.sec.android.app.popupcalculator"
        } else {
            "com.google.android.calculator"
        }
        else -> throw IllegalArgumentException("That common app is not supported.")
    }
