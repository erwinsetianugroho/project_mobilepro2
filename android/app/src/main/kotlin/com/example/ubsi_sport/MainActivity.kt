package com.example.ubsi_sport

import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private companion object {
        const val CHANNEL = "ubsi_sport/whatsapp_share"
        val WHATSAPP_PACKAGES = listOf("com.whatsapp", "com.whatsapp.w4b")
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "sharePdfToWhatsApp") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                try {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "laporan.pdf"
                    val text = call.argument<String>("text")

                    if (bytes == null) {
                        result.error("INVALID_ARGUMENT", "PDF bytes are required", null)
                        return@setMethodCallHandler
                    }

                    result.success(sharePdfToWhatsApp(bytes, fileName, text))
                } catch (e: Exception) {
                    result.error("SHARE_FAILED", e.message, null)
                }
            }
    }

    private fun sharePdfToWhatsApp(
        bytes: ByteArray,
        fileName: String,
        text: String?,
    ): Boolean {
        val dir = File(cacheDir, "shared_reports").apply { mkdirs() }
        val file = File(dir, fileName)
        file.writeBytes(bytes)

        val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)

        for (target in WHATSAPP_PACKAGES) {
            try {
                grantUriPermission(target, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                startActivity(buildSendIntent(uri, text).apply { setPackage(target) })
                Log.d("WhatsAppShare", "Opened $target with PDF")
                return true
            } catch (e: Exception) {
                Log.d("WhatsAppShare", "Could not open $target: ${e.message}")
            }
        }

        return try {
            val chooser = Intent.createChooser(
                buildSendIntent(uri, text),
                "Bagikan PDF",
            ).apply {
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(chooser)
            Log.d("WhatsAppShare", "WhatsApp not found; opened system chooser")
            true
        } catch (e: Exception) {
            Log.e("WhatsAppShare", "Chooser failed: ${e.message}")
            false
        }
    }

    private fun buildSendIntent(uri: Uri, text: String?): Intent =
        Intent(Intent.ACTION_SEND).apply {
            type = "application/pdf"
            putExtra(Intent.EXTRA_STREAM, uri)
            if (!text.isNullOrBlank()) putExtra(Intent.EXTRA_TEXT, text)
            clipData = ClipData.newUri(contentResolver, "Laporan PDF", uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
}
