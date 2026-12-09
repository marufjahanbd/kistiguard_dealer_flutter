import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service to handle camera permissions and file chooser
class PermissionService {
  static const MethodChannel _channel = MethodChannel('kistiguard_dealer/permissions');

  /// Request camera permission
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  /// Check if camera permission is granted
  static Future<bool> isCameraPermissionGranted() async {
    try {
      final status = await Permission.camera.status;
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  /// Open file chooser for WebView file uploads
  static Future<List<String>?> openFileChooser() async {
    try {
      final result = await _channel.invokeMethod<bool>('openFileChooser');
      // The actual file paths will be returned via the WebView's file chooser callback
      return null;
    } on PlatformException catch (e) {
      print('File chooser error: ${e.message}');
    }
    return null;
  }

  /// Request all necessary permissions
  static Future<Map<Permission, PermissionStatus>> requestAllPermissions() async {
    return await [
      Permission.camera,
      Permission.storage,
      Permission.photos,
    ].request();
  }
}