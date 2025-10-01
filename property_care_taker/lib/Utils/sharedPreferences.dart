import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  /// Save common user data (works for Broker or Tenant)
  static Future<void> saveUserData({
    required String token,
    required String userId,
    required String name,
    required String email,
    required String mobileNumber,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('userId', userId);
    await prefs.setString('name', name);
    await prefs.setString('email', email);
    await prefs.setString('mobileNumber', mobileNumber);

    // Save role for clarity (helps you know which login is active)
    final role = email.isNotEmpty ? "broker" : "tenant";
    await prefs.setString('role', role);
  }

  /// Get all saved user data
  static Future<Map<String, String?>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'token': prefs.getString('token'),
      'userId': prefs.getString('userId'),
      'name': prefs.getString('name'),
      'email': prefs.getString('email'),
      'mobileNumber': prefs.getString('mobileNumber'),
      'role': prefs.getString('role'),
    };
  }

  /// Get token only
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// Get userId only
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  /// Save tenant-specific data (extra fields from tenant profile)
  static Future<void> saveTenantData(Map<String, dynamic> tenantData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tenantData', jsonEncode(tenantData));
  }

  /// Get tenant-specific data
  static Future<Map<String, dynamic>?> getTenantData() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString('tenantData');
    if (dataString == null) return null;
    return jsonDecode(dataString);
  }

  /// Clear everything (for logout)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
