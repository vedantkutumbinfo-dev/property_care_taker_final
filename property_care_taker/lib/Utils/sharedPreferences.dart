import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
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
  }

  static Future<Map<String, String?>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'token': prefs.getString('token'),
      'userId': prefs.getString('userId'),
      'name': prefs.getString('name'),
      'email': prefs.getString('email'),
      'mobileNumber': prefs.getString('mobileNumber'),
    };
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  static Future<void> saveTenantData(Map<String, dynamic> tenantData) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('tenantData', jsonEncode(tenantData));
}

static Future<Map<String, dynamic>?> getTenantData() async {
  final prefs = await SharedPreferences.getInstance();
  final dataString = prefs.getString('tenantData');
  if (dataString == null) return null;
  return jsonDecode(dataString);
}
}
