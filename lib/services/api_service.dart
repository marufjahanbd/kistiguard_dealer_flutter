import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_model.dart';
import '../models/user_model.dart';

class ApiService {
  // Production server URL (falls back to local dev if set)
  static const String baseUrl = 'https://kistiguard.bartamanict.com/api';
  // static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android Emulator local

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // 1. Dealer Login
  static Future<Map<String, dynamic>> login(String loginId, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': loginId, 'password': password}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['status'] == 'success') {
        final token = data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        if (data['user'] != null) {
          await prefs.setString('user_data', jsonEncode(data['user']));
        }
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed. Please check credentials.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // 2. Fetch Profile
  static Future<UserModel?> getProfile() async {
    final url = Uri.parse('$baseUrl/auth/profile');
    try {
      final response = await http.get(url, headers: await _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['user'] != null) {
          final user = UserModel.fromJson(data['user']);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_data', jsonEncode(data['user']));
          return user;
        }
      }
    } catch (_) {}
    return null;
  }

  // 3. Logout
  static Future<void> logout() async {
    final url = Uri.parse('$baseUrl/auth/logout');
    try {
      await http.post(url, headers: await _headers());
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  // 4. Fetch Devices
  static Future<List<DeviceModel>> getDevices({String? lockStatus, String? search}) async {
    var queryParams = <String, String>{};
    if (lockStatus != null && lockStatus.isNotEmpty && lockStatus != 'all') {
      queryParams['lock_status'] = lockStatus;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final uri = Uri.parse('$baseUrl/devices').replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    try {
      final response = await http.get(uri, headers: await _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['devices']['data'] ?? data['devices'] ?? [];
        return (list as List).map((e) => DeviceModel.fromJson(e)).toList();
      }
    } catch (e) {
      // Return empty list on failure
    }
    return [];
  }

  // 5. Lock Device (Instant Knox/DevicePolicy remote trigger)
  static Future<Map<String, dynamic>> lockDevice(int deviceId, String? reason) async {
    final url = Uri.parse('$baseUrl/devices/$deviceId/lock');
    try {
      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode({'reason': reason ?? 'KistiGuard Overdue EMI Lock'}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // 6. Unlock Device
  static Future<Map<String, dynamic>> unlockDevice(int deviceId) async {
    final url = Uri.parse('$baseUrl/devices/$deviceId/unlock');
    try {
      final response = await http.post(url, headers: await _headers());
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // 7. Send Custom Overdue Warning
  static Future<Map<String, dynamic>> sendWarning(int deviceId, String message) async {
    final url = Uri.parse('$baseUrl/devices/$deviceId/warning');
    try {
      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode({'message': message}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // 8. Register Device with EMI plan (costs 1 Token)
  static Future<Map<String, dynamic>> registerDevice(Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/devices/register');
    try {
      final response = await http.post(url, headers: await _headers(), body: jsonEncode(body));
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // 9. Fetch Token Packages
  static Future<List<dynamic>> getTokenPackages() async {
    final url = Uri.parse('$baseUrl/tokens/packages');
    try {
      final response = await http.get(url, headers: await _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['packages'] ?? [];
      }
    } catch (_) {}
    return [];
  }

  // 10. Buy Tokens (Submit Payment TrxID)
  static Future<Map<String, dynamic>> buyTokens(Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/tokens/buy');
    try {
      final response = await http.post(url, headers: await _headers(), body: jsonEncode(body));
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }
}
