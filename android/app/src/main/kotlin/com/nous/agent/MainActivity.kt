package com.nous.agent

import android.content.ContentValues
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val galleryChannel = "com.nous.agent/gallery"
    private val hardwareChannel = "com.nous.agent/hardware"
    private val automationSafetyChannel = "com.nous.agent/automation-safety"
    private val providerExecutor = Executors.newSingleThreadExecutor()
    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, galleryChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveImageToGallery" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "Nous_${System.currentTimeMillis()}.jpg"

                    if (bytes == null || bytes.isEmpty()) {
                        result.error("INVALID_DATA", "Image bytes cannot be empty", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val savedUri = saveImageToMediaStore(bytes, fileName)
                        if (savedUri != null) {
                            result.success(savedUri)
                        } else {
                            result.error("SAVE_FAILED", "Failed to save image to MediaStore", null)
                        }
                    } catch (e: Exception) {
                        result.error("EXCEPTION", e.localizedMessage ?: "Unknown error", null)
                    }
                }
                "shareImage" -> {
                    val filePath = call.argument<String>("filePath")
                    val text = call.argument<String>("text") ?: "Created with Nous AI"
                    if (filePath != null) {
                        try {
                            val file = File(filePath)
                            if (file.exists()) {
                                val mimeType = imageMimeType(file)
                                if (mimeType == null) {
                                    result.error("INVALID_IMAGE", "Only valid image files can be shared", null)
                                    return@setMethodCallHandler
                                }
                                val uri = androidx.core.content.FileProvider.getUriForFile(
                                    applicationContext,
                                    "${applicationContext.packageName}.fileprovider",
                                    file
                                )
                                val intent = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                                    type = mimeType
                                    putExtra(android.content.Intent.EXTRA_STREAM, uri)
                                    putExtra(android.content.Intent.EXTRA_TEXT, text)
                                    addFlags(android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                    addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                val chooser = android.content.Intent.createChooser(intent, "Share AI Image via").apply {
                                    addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                applicationContext.startActivity(chooser)
                                result.success(true)
                            } else {
                                result.error("FILE_NOT_FOUND", "File does not exist: $filePath", null)
                            }
                        } catch (e: Exception) {
                            result.error("EXCEPTION", e.localizedMessage ?: "Unknown error", null)
                        }
                    } else {
                        result.error("INVALID_PATH", "File path is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, hardwareChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "snapshot" -> runCatching { HardwareProfiler(applicationContext).snapshot() }
                    .onSuccess(result::success)
                    .onFailure { result.error("PROFILE_UNAVAILABLE", "Device profile is unavailable", null) }
                else -> result.notImplemented()
            }
        }

        val safetyGate = AutomationSafetyRegistry.get(applicationContext)
        val intentDispatcher = AndroidIntentDispatcher(applicationContext, safetyGate)
        val providerDispatcher = ProviderAccessDispatcher(applicationContext, safetyGate)
        val accessibilityDispatcher = AccessibilityDispatcher(safetyGate)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, automationSafetyChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "accessProvider") {
                    providerExecutor.execute {
                        val response = providerDispatcher.access(
                            runId = call.argument("runId"),
                            operation = call.argument("operation"),
                            arguments = call.argument("arguments"),
                            userApproved = call.argument<Boolean>("userApproved") ?: false,
                        )
                        runOnUiThread { result.success(response) }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "requestProviderPermissions") {
                    requestProviderPermissions(call.argument<List<String>>("permissions").orEmpty(), result)
                    return@setMethodCallHandler
                }
                if (call.method == "accessAccessibility") {
                    providerExecutor.execute {
                        val response = accessibilityDispatcher.access(
                            runId = call.argument("runId"),
                            operation = call.argument("operation"),
                            arguments = call.argument("arguments"),
                            userApproved = call.argument<Boolean>("userApproved") ?: false,
                        )
                        runOnUiThread { result.success(response) }
                    }
                    return@setMethodCallHandler
                }
                val decision = when (call.method) {
                    "beginRun" -> {
                        val durationMs = call.argument<Number>("durationMs")?.toLong() ?: 300_000L
                        safetyGate.beginRun(
                            runId = call.argument("runId"),
                            requestedActionLimit = call.argument<Number>("actionLimit")?.toInt(),
                            requestedDurationMs = durationMs,
                        ).also {
                            if (it["allowed"] == true) AutomationWakeLease.acquire(applicationContext, durationMs)
                        }
                    }
                    "authorizeAction" -> safetyGate.authorizeAction(
                        runId = call.argument("runId"),
                        riskName = call.argument("risk"),
                        targetPackage = call.argument("targetPackage"),
                        declaredSensitive = call.argument<Boolean>("declaredSensitive") ?: false,
                        userApproved = call.argument<Boolean>("userApproved") ?: false,
                    )
                    "finishRun" -> safetyGate.finishRun(call.argument("runId")).also { AutomationWakeLease.release() }
                    "emergencyStop" -> safetyGate.emergencyStop(call.argument("reason")).also { AutomationWakeLease.release() }
                    "status" -> safetyGate.status()
                    "executeIntent" -> intentDispatcher.execute(
                        runId = call.argument("runId"),
                        operation = call.argument("operation"),
                        arguments = call.argument("arguments"),
                        userApproved = call.argument<Boolean>("userApproved") ?: false,
                    )
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                result.success(decision)
            }
    }

    private fun requestProviderPermissions(permissions: List<String>, result: MethodChannel.Result) {
        val requested = permissions
            .filter(ALLOWED_PROVIDER_PERMISSIONS::contains)
            .filter { checkSelfPermission(it) != android.content.pm.PackageManager.PERMISSION_GRANTED }
            .distinct()
        if (requested.isEmpty()) {
            result.success(true)
            return
        }
        if (pendingPermissionResult != null) {
            result.error("PERMISSION_BUSY", "Another permission request is already open", null)
            return
        }
        pendingPermissionResult = result
        requestPermissions(requested.toTypedArray(), PROVIDER_PERMISSION_REQUEST)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PROVIDER_PERMISSION_REQUEST) return
        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        result.success(
            grantResults.isNotEmpty() &&
                grantResults.all { it == android.content.pm.PackageManager.PERMISSION_GRANTED },
        )
    }

    override fun onDestroy() {
        pendingPermissionResult?.error("ACTIVITY_CLOSED", "Permission request was interrupted", null)
        pendingPermissionResult = null
        providerExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun saveImageToMediaStore(bytes: ByteArray, fileName: String): String? {
        val mimeType = imageMimeType(bytes) ?: return null
        val extension = MimeTypeMap.getSingleton().getExtensionFromMimeType(mimeType) ?: "jpg"
        val baseName = File(fileName).nameWithoutExtension
            .replace(Regex("[^A-Za-z0-9._-]"), "_")
            .ifBlank { "Nous_${System.currentTimeMillis()}" }
            .take(80)
        val displayName = "$baseName.$extension"
        val resolver = applicationContext.contentResolver
        val contentValues = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, displayName)
            put(MediaStore.Images.Media.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Nous")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        } else {
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI
        }

        val imageUri: Uri? = resolver.insert(collection, contentValues)

        if (imageUri == null) return null

        try {
            val outputStream = resolver.openOutputStream(imageUri)
                ?: run {
                    resolver.delete(imageUri, null, null)
                    return null
                }
            outputStream.use {
                it.write(bytes)
                it.flush()
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                contentValues.clear()
                contentValues.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(imageUri, contentValues, null, null)
            }

            return imageUri.toString()
        } catch (error: Exception) {
            resolver.delete(imageUri, null, null)
            throw error
        }
    }

    private fun imageMimeType(bytes: ByteArray): String? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
        return options.outMimeType?.takeIf { it.startsWith("image/") }
    }

    private fun imageMimeType(file: File): String? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.path, options)
        return options.outMimeType?.takeIf { it.startsWith("image/") }
    }

    private companion object {
        const val PROVIDER_PERMISSION_REQUEST = 7301
        val ALLOWED_PROVIDER_PERMISSIONS = setOf(
            android.Manifest.permission.READ_CONTACTS,
            android.Manifest.permission.READ_CALENDAR,
            android.Manifest.permission.WRITE_CALENDAR,
            android.Manifest.permission.READ_CALL_LOG,
            android.Manifest.permission.READ_SMS,
            android.Manifest.permission.READ_MEDIA_IMAGES,
            android.Manifest.permission.READ_EXTERNAL_STORAGE,
        )
    }
}
