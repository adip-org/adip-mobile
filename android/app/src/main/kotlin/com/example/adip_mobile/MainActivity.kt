package com.example.adip_mobile

import android.content.ActivityNotFoundException
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val REPORT_CHANNEL = "com.farmwise.adip/report_export"
        private const val DEFAULT_XLSX_MIME =
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            REPORT_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveAndShare" -> handleSaveAndShare(call.arguments, result)
                "clearCachedReports" -> {
                    clearReportCacheDir()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handleSaveAndShare(arguments: Any?, result: MethodChannel.Result) {
        val args = arguments as? Map<*, *>
        val rawName = args?.get("filename") as? String
        val mimeType = args?.get("mimeType") as? String ?: DEFAULT_XLSX_MIME
        val bytes = args?.get("bytes") as? ByteArray
        if (bytes == null || bytes.isEmpty()) {
            result.error("INVALID_BYTES", "Export file bytes are missing.", null)
            return
        }

        try {
            val dir = File(cacheDir, "reports").apply { mkdirs() }
            val safeName = sanitizeFilename(rawName)
            val outFile = File(dir, safeName)
            outFile.writeBytes(bytes)

            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                outFile,
            )
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = mimeType
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            try {
                startActivity(Intent.createChooser(shareIntent, safeName))
            } catch (_: ActivityNotFoundException) {
                // Keep cached file path available even if no share target exists.
            }
            result.success(outFile.absolutePath)
        } catch (e: Exception) {
            result.error("EXPORT_FAILED", e.message, null)
        }
    }

    private fun clearReportCacheDir() {
        val dir = File(cacheDir, "reports")
        if (dir.exists()) {
            dir.deleteRecursively()
        }
    }

    private fun sanitizeFilename(rawName: String?): String {
        val base = rawName?.substringAfterLast('/')?.substringAfterLast('\\')
            ?.replace(Regex("[^A-Za-z0-9._-]"), "_")
            ?.takeIf { it.isNotBlank() }
            ?: "FarmWise-cases.xlsx"
        return if (base.endsWith(".xlsx")) base else "$base.xlsx"
    }
}
