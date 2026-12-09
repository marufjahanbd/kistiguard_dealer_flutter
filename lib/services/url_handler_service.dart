import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service to handle special URLs like tel:, mailto:, intent://, etc.
class UrlHandlerService {
  static const MethodChannel _channel = MethodChannel('kistiguard_dealer/url_handler');

  /// Check if a URL is a special URL that should be handled natively
  static bool isSpecialUrl(String url) {
    if (url == null || url.isEmpty) return false;

    // Phone dialer
    if (url.startsWith('tel:')) return true;

    // WhatsApp / Mail
    if (url.startsWith('mailto:') || url.contains('wa.me') || url.startsWith('whatsapp:')) return true;

    // APK download
    if (url.endsWith('.apk') || 
        url.contains('kistiguard-client.apk') ||
        url.contains('/download/kistiguard') || 
        url.contains('/downloads/kistiguard')) return true;

    // Intent / Deep-link URLs (bKash / Nagad app intents)
    if (url.startsWith('intent://')) return true;

    // Other non-HTTP custom schemes (e.g. bkash://, nagad://)
    if (!url.startsWith('http://') && 
        !url.startsWith('https://') && 
        !url.startsWith('about:') && 
        !url.startsWith('javascript:')) return true;

    return false;
  }

  /// Check if URL should be opened in external browser (YouTube, Facebook, etc.)
  static bool isExternalBrowserUrl(String url) {
    if (url == null || url.isEmpty) return false;
    return url.contains('youtube.com') || url.contains('youtu.be')
        || url.contains('facebook.com') || url.contains('fb.com');
  }

  /// Handle a special URL
  static Future<bool> handleSpecialUrl(String url) async {
    if (url == null || url.isEmpty) return false;

    // Phone dialer
    if (url.startsWith('tel:')) {
      try {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      } catch (e) {
        // Ignore errors
      }
      return true;
    }

    // WhatsApp / Mail
    if (url.startsWith('mailto:') || url.contains('wa.me') || url.startsWith('whatsapp:')) {
      try {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        // Ignore errors
      }
      return true;
    }

    // APK download - handled by DownloadService
    if (url.endsWith('.apk') || 
        url.contains('kistiguard-client.apk') ||
        url.contains('/download/kistiguard') || 
        url.contains('/downloads/kistiguard')) {
      // This will be handled by the WebView's download listener
      return true;
    }

    // Intent / Deep-link URLs (bKash / Nagad app intents)
    if (url.startsWith('intent://')) {
      try {
        // Try to launch the intent
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        // If intent fails, try to extract fallback URL
        // This is a simplified version - in production you'd parse the intent properly
      }
      return true;
    }

    // Other non-HTTP custom schemes (e.g. bkash://, nagad://)
    if (!url.startsWith('http://') && 
        !url.startsWith('https://') && 
        !url.startsWith('about:') && 
        !url.startsWith('javascript:')) {
      try {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        // Ignore errors
      }
      return true;
    }

    return false;
  }

  /// Open URL in external browser
  static Future<void> openInExternalBrowser(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Ignore errors
    }
  }
}