import 'dart:async';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_handling.dart' as auth_error;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _canCheckBiometrics = false;
  List<BiometricType> _availableBiometrics = [];
  bool _isAuthenticated = false;

  BiometricService() {
    _init();
  }

  Future<void> _init() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final types = await _localAuth.getAvailableBiometrics;

    _canCheckBiometrics = canCheck;
    _availableBiometrics = types.where((type) {
      if (type == BiometricType.strong) return true;
      if (type == BiometricType.weak) return true;
      return false;
    }).toList();
  }

  bool get canCheckBiometrics => _canCheckBiometrics;
  List<BiometricType> get availableBiometrics => _availableBiometrics;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> authenticate({
    required String reason,
    required bool isEnrollment,
    required VoidCallback onSuccess,
    required VoidCallback onError,
    required VoidCallback onFailed,
  }) async {
    if (!_canCheckBiometrics) {
      onError();
      return false;
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: true,
          useErrorDialog: true,
          stickyAuth: true,
          sensitiveTransaction: true,
        ),
      );

      _isAuthenticated = authenticated;
      if (authenticated) {
        onSuccess();
        return true;
      } else {
        onFailed();
        return false;
      }
    } on auth_error.NotAvailableException {
      onError();
      return false;
    } on auth_error.PermanentErrorException {
      onError();
      return false;
    } catch (e) {
      onError();
      return false;
    }
  }

  Future<void> enroll() async {
    // For enrollment, we just mark as authenticated since
    // the native app handles the actual enrollment flow
    final prefs = await SharedPreferences.getInstance();
    final aid = '';
    final bioToken = 'bio_native_$aid';
    await prefs.setString('auth_token', bioToken);
    _isAuthenticated = true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _isAuthenticated = false;
  }
}