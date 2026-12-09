import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KistiGuardApp());
}

class KistiGuardApp extends StatelessWidget {
  const KistiGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WebViewScreen(),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  final String initialUrl = 'https://kistiguard.bartamanict.com/dealer';
  final LocalAuthentication _auth = LocalAuthentication();

  // MethodChannels for native communication
  final MethodChannel _downloadChannel = const MethodChannel('kistiguard_dealer/download');
  final MethodChannel _permissionChannel = const MethodChannel('kistiguard_dealer/permissions');
  final MethodChannel _biometricChannel = const MethodChannel('kistiguard_dealer/biometric');
  final MethodChannel _urlChannel = const MethodChannel('kistiguard_dealer/url_handler');

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (_isSpecialUrl(request.url)) {
              _handleSpecialUrl(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            // Handle error - could inject JS to show offline page
          },
        ),
      )
      ..addJavaScriptChannel('AndroidBiometric', onMessageReceived: (message) {
        _handleBiometricFromJS(message.message);
      })
      ..addJavaScriptChannel('AndroidConfig', onMessageReceived: (message) {
        // Config bridge - handle get/set target URL
      })
      ..addJavaScriptChannel('AndroidDownload', onMessageReceived: (message) {
        _handleDownloadFromJS(message.message);
      })
      ..loadRequest(Uri.parse(initialUrl));
  }

  bool _isSpecialUrl(String url) {
    return url.startsWith('tel:') ||
        url.startsWith('mailto:') ||
        url.contains('wa.me') ||
        url.startsWith('whatsapp:') ||
        url.startsWith('intent://') ||
        url.endsWith('.apk') ||
        url.contains('kistiguard-client.apk') ||
        url.contains('/download/kistiguard') ||
        url.contains('/downloads/kistiguard') ||
        (!url.startsWith('http://') &&
            !url.startsWith('https://') &&
            !url.startsWith('about:') &&
            !url.startsWith('javascript:'));
  }

  Future<void> _handleSpecialUrl(String url) async {
    try {
      // First try native handler via MethodChannel
      try {
        final handled = await _urlChannel.invokeMethod<bool>('handleSpecialUrl', {'url': url});
        if (handled == true) return;
      } catch (e) {
        // Fall through to url_launcher
      }

      // Fallback to url_launcher
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> _handleBiometricFromJS(String action) async {
    try {
      // Parse action - could be "authenticate" or "enroll"
      final parts = action.split('|');
      final actionType = parts.isNotEmpty ? parts[0] : 'authenticate';
      final title = parts.length > 1 ? parts[1] : 'কিসতিগার্ড লগইন';
      final subtitle = parts.length > 2 ? parts[2] : 'ফিঙ্গারপ্রিন্ট স্পর্শ করে একাউন্টে প্রবেশ করুন';
      final isEnrollment = parts.length > 3 ? parts[3] == 'true' : false;

      final available = await _biometricChannel.invokeMethod<bool>('isAvailable');
      if (available != true) {
        _controller.runJavaScript(
            "if(window.onAndroidBiometricError) window.onAndroidBiometricError('Biometric not available');");
        return;
      }

      final token = await _biometricChannel.invokeMethod<String>('authenticate', {
        'title': title,
        'subtitle': subtitle,
        'isEnrollment': isEnrollment,
      });

      if (token != null) {
        if (isEnrollment) {
          _controller.runJavaScript(
              "if(window.onAndroidBiometricEnrolled) window.onAndroidBiometricEnrolled('$token');");
        } else {
          _controller.runJavaScript(
              "if(window.onAndroidBiometricLogin) window.onAndroidBiometricLogin('$token');");
        }
      }
    } on PlatformException catch (e) {
      _controller.runJavaScript(
          "if(window.onAndroidBiometricError) window.onAndroidBiometricError('${e.message}');");
    } catch (e) {
      _controller.runJavaScript(
          "if(window.onAndroidBiometricError) window.onAndroidBiometricError('Error: $e');");
    }
  }

  Future<void> _handleDownloadFromJS(String url) async {
    try {
      final result = await _downloadChannel.invokeMethod<String>(
        'enqueueApkDownload',
        {'url': url},
      );
      if (result != null) {
        _controller.runJavaScript(
            "if(window.onAndroidDownloadSuccess) window.onAndroidDownloadSuccess('$result');");
      } else {
        _controller.runJavaScript(
            "if(window.onAndroidDownloadError) window.onAndroidDownloadError('Download failed');");
      }
    } on PlatformException catch (e) {
      _controller.runJavaScript(
          "if(window.onAndroidDownloadError) window.onAndroidDownloadError('${e.message}');");
    } catch (e) {
      _controller.runJavaScript(
          "if(window.onAndroidDownloadError) window.onAndroidDownloadError('Error: $e');");
    }
  }

  Future<void> _requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      if (status.isGranted) {
        _controller.runJavaScript("if(window.onCameraPermissionGranted) window.onCameraPermissionGranted();");
      } else {
        _controller.runJavaScript("if(window.onCameraPermissionDenied) window.onCameraPermissionDenied();");
      }
    } catch (e) {
      _controller.runJavaScript("if(window.onCameraPermissionDenied) window.onCameraPermissionDenied();");
    }
  }

  Future<void> _openFileChooser() async {
    try {
      await _permissionChannel.invokeMethod<bool>('openFileChooser');
    } catch (e) {
      // Ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: WebViewWidget(controller: _controller)),
    );
  }
}
