import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Platform channel name for communication between Flutter and native code
const MethodChannel _methodChannel = MethodChannel('kistiguard_dealer/download');

/// Method names for the platform channel
const MethodChannel _channelMethodEnqueueDownload = 'enqueueApkDownload';
const MethodChannel _channelMethodOpenUrl = 'openUrlInNativeBrowser';

/// Interface for download callbacks
typedef DownloadSuccessCallback = void Function(String filePath);
typedef DownloadErrorCallback = void Function(String error);
typedef UrlOpenCallback = void Function();

/// Singleton class to handle APK downloads and opening URLs in native browser
class DownloadService {
  static final DownloadService _instance = DownloadService._internal();
  factory DownloadService() => _instance;
  DownloadService._internal();

  final _downloadCompleters = <String, Completer<String>>{};
  final _urlOpenCompleters = <String, Completer>{};

  /// Initialize the platform channel and set up method call handlers
  void init() {
    // Method calls are handled via WebView onDownloadStart
  }

  /// Enqueue an APK download using Android's DownloadManager
  /// Returns a completer that completes when download is complete
  Future<String> enqueueApkDownload({
    required String url,
    required DownloadSuccessCallback onSuccess,
    required DownloadErrorCallback onError,
  }) async {
    final completer = Completer<String>();
    _downloadCompleters[url] = completer;

    try {
      final result = await _methodChannel
          .invokeMethod<String>('$_channelMethodEnqueueDownload', {'url': url});

      if (result != null) {
        // Download was enqueued successfully
        completer.complete(result);
        onSuccess?.call(result);
      } else {
        completer.completeError('Download failed');
        onError?.call('Download failed');
      }
    } on PlatformException catch (e) {
      completer.completeError(e.message ?? 'Platform error');
      onError?.call(e.message ?? 'Platform error');
    }

    return completer.future;
  }

  /// Open a URL in the native Android browser
  Future<void> openUrlInNativeBrowser({required String url, required UrlOpenCallback onOpened}) async {
    final completer = Completer();
    _urlOpenCompleters[url] = completer;

    try {
      await _methodChannel
          .invokeMethod<void>('$_channelMethodOpenUrl', {'url': url});
      onOpened?.call();
      completer.complete();
    } on PlatformException catch (e) {
      completer.completeError(e.message ?? 'Platform error');
    }

    return completer.future;
  }

  /// Cancel a pending download
  void cancelDownload(String url) {
    _downloadCompleters.remove(url);
  }

  /// Clear all pending downloads
  void clearAll() {
    _downloadCompleters.clear();
    _urlOpenCompleters.clear();
  }
}