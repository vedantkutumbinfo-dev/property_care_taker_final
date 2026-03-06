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
    String? altMoNo,
    String? address1,
    String? address2,
    String? businessName,
    String? officeAddress,
    String? gender,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('userId', userId);
    await prefs.setString('name', name);
    await prefs.setString('email', email);
    await prefs.setString('mobileNumber', mobileNumber);

    if (altMoNo != null) {
      await prefs.setString('altMoNo', altMoNo);
    }

    if (address1 != null) {
      await prefs.setString('address1', address1);
    }

    if (address2 != null) {
      await prefs.setString('address2', address2);
    }

    if (businessName != null) {
      await prefs.setString('businessName', businessName);
    }

    if (officeAddress != null) {
      await prefs.setString('officeAddress', officeAddress);
    }

    // Save role for clarity (helps you know which login is active)
    final role = email.isNotEmpty ? "broker" : "tenant";
    await prefs.setString('role', role);
  }

  static Future<void> saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImage', path);
  }

  static Future<String?> getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('profileImage');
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
      'altMoNo': prefs.getString('altMoNo'),
      'address1': prefs.getString('address1'), // ✅ ADD
      'address2': prefs.getString('address2'),
      'businessName': prefs.getString('businessName'),
      'officeAddress': prefs.getString('officeAddress'),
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

  static Future<void> saveQrImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('qrImage', path);
  }

  static Future<String?> getQrImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('qrImage');
  }

  // 🔹 Save UPI ID
  static Future<void> saveUpiId(String upi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('upiId', upi);
  }

  // 🔹 Get UPI ID
  static Future<String?> getUpiId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('upiId');
  }

  /// Clear everything (for logout)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
