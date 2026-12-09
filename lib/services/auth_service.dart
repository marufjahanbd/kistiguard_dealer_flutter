import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'biometric_service.dart';

class AuthService extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  final BiometricService _biometricService = BiometricService();

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  // Initialize and check persistent session
  Future<bool> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userData = prefs.getString('user_data');

    if (token != null && userData != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(userData));
        notifyListeners();
        // Background refresh profile from server
        _refreshProfile();
        return true;
      } catch (_) {}
    }
    return false;
  }

  Future<void> _refreshProfile() async {
    final updated = await ApiService.getProfile();
    if (updated != null) {
      _currentUser = updated;
      notifyListeners();
    }
  }

  Future<bool> login(String loginId, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await ApiService.login(loginId, password);
    _isLoading = false;

    if (result['success']) {
      final userJson = result['data']['user'];
      if (userJson != null) {
        _currentUser = UserModel.fromJson(userJson);
      }
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithBiometric() async {
    final authenticated = await _biometricService.authenticate(
      reason: 'কিসতিগার্ড লগইন জন্য বায়োমেট্রিক প্রমাণীকরণ',
      isEnrollment: false,
      onSuccess: () {
        // Biometric succeeded - get token and login
        // The biometric service already stored the token in shared prefs
        // Now we need to load the user and notify
        _initFromStoredToken();
      },
      onError: () {
        // Biometric failed or not available
      },
      onFailed: () {
        // Biometric failed
      },
    );
    return authenticated;
  }

  Future<void> _initFromStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userData = prefs.getString('user_data');

    if (token != null && userData != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(userData));
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> logout() async {
    await _biometricService.logout();
    await ApiService.logout();
    _currentUser = null;
    notifyListeners();
  }
}
