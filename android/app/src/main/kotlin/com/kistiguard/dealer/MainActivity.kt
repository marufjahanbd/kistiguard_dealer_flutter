package com.kistiguard.dealer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.Settings
import android.webkit.CookieManager
import android.webkit.ValueCallback
import androidx.annotation.NonNull
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import java.util.UUID
import java.util.concurrent.Executor

class MainActivity : FlutterActivity() {

    private val CHANNEL_DOWNLOAD = "kistiguard_dealer/download"
    private val CHANNEL_PERMISSION = "kistiguard_dealer/permissions"
    private val CHANNEL_BIOMETRIC = "kistiguard_dealer/biometric"
    private val CHANNEL_URL = "kistiguard_dealer/url_handler"

    private val PREFS_NAME = "kistiguard_dealer_prefs"
    private val KEY_BIO_TOKEN = "device_bio_token"
    private val TARGET_URL_KEY = "target_url"
    private val DEFAULT_TARGET_URL = BuildConfig.BASE_URL

    private lateinit var downloadService: DownloadService

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        downloadService = DownloadService(this)

        // Download channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_DOWNLOAD).setMethodCallHandler { call, result ->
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

        // Permission channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_PERMISSION).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestCameraPermission" -> {
                    val granted = ContextCompat.checkSelfPermission(this, android.Manifest.permission.CAMERA) == android.content.pm.PackageManager.PERMISSION_GRANTED
                    if (!granted) {
                        // Request permission - result will come via onRequestPermissionsResult
                        // For now, return false to indicate permission not yet granted
                        result.success(false)
                    } else {
                        result.success(true)
                    }
                }
                "openFileChooser" -> {
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // Biometric channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_BIOMETRIC).setMethodCallHandler { call, result ->
            when (call.method) {
                "authenticate" -> {
                    val title = call.argument<String>("title") ?: "কিসতিগার্ড লগইন"
                    val subtitle = call.argument<String>("subtitle") ?: "ফিঙ্গারপ্রিন্ট স্পর্শ করে একাউন্টে প্রবেশ করুন"
                    val isEnrollment = call.argument<Boolean>("isEnrollment") ?: false
                    authenticateBiometric(title, subtitle, isEnrollment, result)
                }
                "isAvailable" -> {
                    val available = isBiometricAvailable()
                    result.success(available)
                }
                else -> result.notImplemented()
            }
        }

        // URL handler channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_URL).setMethodCallHandler { call, result ->
            when (call.method) {
                "handleSpecialUrl" -> {
                    val url = call.argument<String>("url") ?: return@setMethodCallHandler result.success(false)
                    val handled = handleSpecialUrl(url)
                    result.success(handled)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isBiometricAvailable(): Boolean {
        return try {
            val biometricManager = BiometricManager.from(this)
            biometricManager.canAuthenticate(
                BiometricManager.Authenticators.BIOMETRIC_STRONG or
                    BiometricManager.Authenticators.BIOMETRIC_WEAK
            ) == BiometricManager.BIOMETRIC_SUCCESS
        } catch (e: Exception) {
            false
        }
    }

    private fun authenticateBiometric(title: String, subtitle: String, isEnrollment: Boolean, result: MethodChannel.Result) {
        val executor = ContextCompat.getMainExecutor(this)
        val callback = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationError(errorCode: Int, errorString: CharSequence) {
                super.onAuthenticationError(errorCode, errorString)
                result.error("BIOMETRIC_ERROR", errorString.toString(), null)
            }

            override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                super.onAuthenticationSucceeded(result)
                // Generate or retrieve bio token
                val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                var bioToken = prefs.getString(KEY_BIO_TOKEN, null)
                if (bioToken == null || isEnrollment) {
                    val aid = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
                    bioToken = "bio_native_" + (aid ?: UUID.randomUUID().toString().replace("-", ""))
                    prefs.edit().putString(KEY_BIO_TOKEN, bioToken).apply()
                }
                result.success(bioToken)
            }

            override fun onAuthenticationFailed() {
                super.onAuthenticationFailed()
                result.error("BIOMETRIC_FAILED", "Authentication failed", null)
            }
        }

        val promptInfo = BiometricPrompt.PromptInfo.Builder()
            .setTitle(title)
            .setSubtitle(subtitle)
            .setNegativeButtonText("বাতিল")
            .setAllowedAuthenticators(
                BiometricManager.Authenticators.BIOMETRIC_STRONG or
                    BiometricManager.Authenticators.BIOMETRIC_WEAK
            )
            .build()

        BiometricPrompt(this, executor, callback).authenticate(promptInfo)
    }

    private fun handleSpecialUrl(url: String): Boolean {
        if (url.isEmpty()) return false

        // Phone dialer
        if (url.startsWith("tel:")) {
            try {
                startActivity(Intent(Intent.ACTION_DIAL, Uri.parse(url)))
                return true
            } catch (e: Exception) {
                return true
            }
        }

        // WhatsApp / Mail
        if (url.startsWith("mailto:") || url.contains("wa.me") || url.startsWith("whatsapp:")) {
            try {
                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (e: Exception) {
                return true
            }
        }

        // APK download
        if (url.endsWith(".apk") || url.contains("kistiguard-client.apk") ||
            url.contains("/download/kistiguard") || url.contains("/downloads/kistiguard")) {
            val downloadId = downloadService.enqueueApkDownload(url)
            return downloadId != null
        }

        // Intent / Deep-link URLs
        if (url.startsWith("intent://")) {
            try {
                val intent = Intent.parseUri(url, Intent.URI_INTENT_SCHEME)
                if (intent.resolveActivity(packageManager) != null) {
                    startActivity(intent)
                    return true
                }
                val fallbackUrl = intent.getStringExtra("browser_fallback_url")
                if (fallbackUrl != null) {
                    // Load fallback in webview - handled by Flutter side
                    return true
                }
            } catch (e: Exception) {
                // Ignore
            }
            return true
        }

        // Other non-HTTP custom schemes
        if (!url.startsWith("http://") && !url.startsWith("https://") &&
            !url.startsWith("about:") && !url.startsWith("javascript:")) {
            try {
                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (e: Exception) {
                return true
            }
        }

        return false
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        // Handle camera permission result
    }
}

class DownloadService(private val context: Context) {

    fun enqueueApkDownload(url: String): String? {
        return try {
            val request = DownloadManager.Request(Uri.parse(url))
            request.setTitle("KistiGuard Client APK")
            request.setDescription("ডাউনলোড হচ্ছে, অনুগ্রহ করে অপেক্ষা করুন...")
            request.setNotificationVisibility(
                DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
            )
            request.setMimeType("application/vnd.android.package-archive")

            val downloadsDir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
            if (downloadsDir != null) {
                request.setDestinationUri(Uri.parse("file://${downloadsDir.path}/kistiguard-client.apk"))
            }

            val cookieManager = CookieManager.getInstance()
            val cookie = cookieManager.getCookie(url)
            if (cookie != null) request.addRequestHeader("Cookie", cookie)

            request.addRequestHeader("User-Agent", "Mozilla/5.0 (Android; Mobile)")

            val downloadManager = context.getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
            val downloadId = downloadManager.enqueue(request)
            downloadId.toString()
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    fun openUrlInNativeBrowser(url: String) {
        try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
