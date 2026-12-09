package com.kistiguard.dealer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import androidx.annotation.NonNull

class MainActivity : FlutterActivity() {

    private val METHOD_CHANNEL = "kistiguard_dealer/download"
    private val PERMISSION_CHANNEL = "kistiguard_dealer/permissions"

    private lateinit var downloadService: DownloadService

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        downloadService = DownloadService(this)

        // MethodChannel for APK download and opening URLs in native browser
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "enqueueApkDownload" -> {
                    val url = call.argument<String>("url") ?: return@setMethodCallHandler result.success(null)
                    val downloadId = downloadService.enqueueApkDownload(url)
                    result.success(downloadId)
                }
                "openUrlInNativeBrowser" -> {
                    val url = call.argument<String>("url") ?: return@setMethodCallHandler result.success(false)
                    downloadService.openUrlInNativeBrowser(url)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // MethodChannel for file chooser and camera permission
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PERMISSION_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openFileChooser" -> {
                    // File chooser is handled by the WebView if present, or by permission_handler plugin
                    // For native Flutter UI app, we delegate to the plugin
                    result.success(true)
                }
                "requestCameraPermission" -> {
                    // Camera permission is handled by permission_handler plugin
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
