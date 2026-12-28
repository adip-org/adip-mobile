package com.example.adip_mobile

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val REPORT_CHANNEL = "com.farmwise.adip/report_export"
        private const val PHOTO_PICKER_CHANNEL = "com.farmwise.adip/photo_picker"
        private const val REQUEST_PICK_PHOTO = 4102
        private const val MAX_PICKED_BYTES = 16 * 1024 * 1024
        private const val DEFAULT_XLSX_MIME =
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    }

    private var pendingPhotoResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, REPORT_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveAndShare" -> handleSaveAndShare(call.arguments, result)
                "clearCachedReports" -> {
                    clearReportCacheDir()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, PHOTO_PICKER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickPhoto" -> handlePickPhoto(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun handlePickPhoto(result: MethodChannel.Result) {
        if (pendingPhotoResult != null) {
            result.error("PICKER_BUSY", "A photo picker request is already active.", null)
            return
        }
        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
            type = "image/*"
            addCategory(Intent.CATEGORY_OPENABLE)
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/jpeg", "image/png"))
        }
        pendingPhotoResult = result
        try {
            startActivityForResult(intent, REQUEST_PICK_PHOTO)
        } catch (e: Exception) {
            pendingPhotoResult = null
            result.error("PICKER_UNAVAILABLE", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_PICK_PHOTO) return

        val pending = pendingPhotoResult ?: return
        pendingPhotoResult = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending.success(null)
            return
        }

        try {
            val bytes = readUriBytes(uri)
            val fileName = resolveDisplayName(uri) ?: "crop_photo.jpg"
            pending.success(mapOf("bytes" to bytes, "fileName" to fileName))
        } catch (e: Exception) {
            pending.error("PICK_FAILED", e.message, null)
        }
    }

    private fun readUriBytes(uri: Uri): ByteArray {
        val stream = contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("Could not open selected image.")
        stream.use { input ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(16 * 1024)
            var total = 0
            while (true) {
                val read = input.read(buffer)
                if (read <= 0) break
                total += read
                if (total > MAX_PICKED_BYTES) {
                    throw IllegalArgumentException("Selected image exceeds size limit.")
                }
                output.write(buffer, 0, read)
            }
            return output.toByteArray()
        }
    }

    private fun resolveDisplayName(uri: Uri): String? {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) return cursor.getString(idx)
                }
            }
        return null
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
