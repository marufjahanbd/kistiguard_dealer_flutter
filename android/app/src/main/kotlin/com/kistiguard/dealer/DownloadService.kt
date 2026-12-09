package com.kistiguard.dealer

import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.webkit.CookieManager
import androidx.annotation.NonNull

class DownloadService(private val context: Context) {

    fun enqueueApkDownload(url: String): String? {
        try {
            val request = DownloadManager.Request(Uri.parse(url))
            request.setTitle("KistiGuard Client APK")
            request.setDescription("ডাউনলোড হচ্ছে, অনুগ্রহ করে অপেক্ষা করুন...")
            request.setNotificationVisibility(
                DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
            )
            request.setMimeType("application/vnd.android.package-archive")

            // Set destination to Downloads folder
            val downloadsDir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
            if (downloadsDir != null) {
                request.setDestinationUri(Uri.parse("file://${downloadsDir.path}/kistiguard-client.apk"))
            }

            // Add headers
            val cookieManager = CookieManager.getInstance()
            val cookie = cookieManager.getCookie(url)
            if (cookie != null) request.addRequestHeader("Cookie", cookie)

            request.addRequestHeader("User-Agent", "Mozilla/5.0 (Android; Mobile)")

            val downloadManager = context.getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
            val downloadId = downloadManager.enqueue(request)

            return "${downloadId}"
        } catch (e: Exception) {
            e.printStackTrace()
            return null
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