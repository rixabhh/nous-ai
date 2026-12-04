package com.nous.agent

import android.app.ActivityManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager
import android.os.StatFs
import java.io.File

internal class HardwareProfiler(private val context: Context) {
    fun snapshot(): Map<String, Any?> {
        val activityManager = context.getSystemService(ActivityManager::class.java)
        val memory = ActivityManager.MemoryInfo().also(activityManager::getMemoryInfo)
        val storage = StatFs(context.filesDir.absolutePath)
        val coreIds = cpuCoreIds()
        val vulkanVersion = featureVersion(PackageManager.FEATURE_VULKAN_HARDWARE_VERSION)

        return mapOf(
            "capturedAtEpochMs" to System.currentTimeMillis(),
            "androidSdkInt" to Build.VERSION.SDK_INT,
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "socModel" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) Build.SOC_MODEL else null,
            "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
            "memory" to mapOf(
                "totalBytes" to memory.totalMem,
                "availableBytes" to memory.availMem,
                "lowMemoryThresholdBytes" to memory.threshold,
                "lowMemory" to memory.lowMemory,
                "lowRamDevice" to activityManager.isLowRamDevice,
            ),
            "storage" to mapOf(
                "totalBytes" to storage.totalBytes,
                "availableBytes" to storage.availableBytes,
            ),
            "cpu" to mapOf(
                "logicalCoreCount" to coreIds.size,
                "cores" to coreIds.map { id ->
                    mapOf(
                        "id" to id,
                        "maxFrequencyKhz" to maxFrequencyKhz(id),
                    )
                },
                "features" to cpuFeatures(),
            ),
            "vulkan" to mapOf(
                "supported" to (vulkanVersion != null),
                "apiVersion" to vulkanVersion,
                "hardwareLevel" to featureVersion(
                    PackageManager.FEATURE_VULKAN_HARDWARE_LEVEL,
                    allowZero = true,
                ),
            ),
            "thermalStatus" to thermalStatus(),
        )
    }

    private fun cpuCoreIds(): List<Int> {
        val ids = File("/sys/devices/system/cpu").listFiles()
            ?.mapNotNull { CPU_DIRECTORY.matchEntire(it.name)?.groupValues?.get(1)?.toIntOrNull() }
            ?.sorted()
            .orEmpty()
        if (ids.isNotEmpty()) return ids
        return List(Runtime.getRuntime().availableProcessors().coerceAtLeast(1)) { it }
    }

    private fun maxFrequencyKhz(coreId: Int): Long? {
        val directory = File("/sys/devices/system/cpu/cpu$coreId/cpufreq")
        return listOf("cpuinfo_max_freq", "scaling_max_freq")
            .asSequence()
            .map { File(directory, it) }
            .filter(File::isFile)
            .mapNotNull { file -> runCatching { file.readText().trim().toLong() }.getOrNull() }
            .firstOrNull { it > 0 }
    }

    private fun cpuFeatures(): List<String> = runCatching {
        File("/proc/cpuinfo").useLines { lines ->
            lines
                .filter { line ->
                    line.startsWith("Features", ignoreCase = true) ||
                        line.startsWith("flags", ignoreCase = true)
                }
                .flatMap { line -> line.substringAfter(':', "").trim().splitToSequence(Regex("\\s+")) }
                .filter(String::isNotBlank)
                .map(String::lowercase)
                .distinct()
                .sorted()
                .toList()
        }
    }.getOrDefault(emptyList())

    private fun featureVersion(name: String, allowZero: Boolean = false): Int? =
        context.packageManager.systemAvailableFeatures
            .firstOrNull { it.name == name }
            ?.version
            ?.takeIf { it > 0 || (allowZero && it == 0) }

    private fun thermalStatus(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return "unavailable"
        return when (context.getSystemService(PowerManager::class.java).currentThermalStatus) {
            PowerManager.THERMAL_STATUS_NONE -> "none"
            PowerManager.THERMAL_STATUS_LIGHT -> "light"
            PowerManager.THERMAL_STATUS_MODERATE -> "moderate"
            PowerManager.THERMAL_STATUS_SEVERE -> "severe"
            PowerManager.THERMAL_STATUS_CRITICAL -> "critical"
            PowerManager.THERMAL_STATUS_EMERGENCY -> "emergency"
            PowerManager.THERMAL_STATUS_SHUTDOWN -> "shutdown"
            else -> "unknown"
        }
    }

    private companion object {
        val CPU_DIRECTORY = Regex("cpu(\\d+)")
    }
}
