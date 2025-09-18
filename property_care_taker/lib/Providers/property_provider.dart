// import 'dart:convert';
// //import 'dart:nativewrappers/_internal/vm/lib/developer.dart';
// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// class PropertyProvider with ChangeNotifier {
//   final List<Map<String, String>> _properties = [];

//   List<Map<String, String>> get properties => _properties;

//   void addProperty(Map<String, String> property) {
//     _properties.add(property);
//     notifyListeners();
//   }

//   void clearProperties() {
//     _properties.clear();
//     notifyListeners();
//   }
// }

/*
class PropertyProvider with ChangeNotifier {
  List<Map<String, dynamic>> _properties = [];

  List<Map<String, dynamic>> get properties => _properties;

  void addProperty(Map<String, dynamic> property) {
    _properties.add(property);
    notifyListeners();
  }
  /// Replace entire property list (used after fetching from API)
  void setProperties(List<Map<String, String>> properties) {
    _properties = properties;
    notifyListeners();
  }

  void clearProperties() {
    _properties.clear();
    notifyListeners();
  }

  Future<Map<String, dynamic>> fetchPropertyById(String id, String token) async {
    log("Fetching property details for ID(in provider): $id");
    log("Token being used: $token");

  dynamic propertyId = id;
  if (id.isEmpty) {
    throw Exception("Property ID cannot be empty");
  }
  
  final response = await http.get(Uri.parse("https://pct-backend-production-3ff6.up.railway.app/api/property/fetch?id=$id"),
  headers: {
      'Content-Type': 'application/json',
      //'Authorization': 'Bearer $token',
      'x-access-token': token,
    },);
    
    log("Response status: ${response.statusCode}");
    log("Response body: ${response.body}");

  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);
    if (body['success'] == true && body['data'] != null) {
      return body['data']; 
    } else {
      throw Exception("Property not found");
    }
  } else {
    throw Exception("Failed to load property");
  }
}
}
*/
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PropertyProvider with ChangeNotifier {
  List<Map<String, dynamic>> _properties = [];

  List<Map<String, dynamic>> get properties => _properties;

  /// Add single property
  void addProperty(Map<String, dynamic> property) {
    _properties.add(property);
    notifyListeners();
  }

  /// Replace the entire property list
  void setProperties(List<Map<String, dynamic>> properties) {
    _properties = properties;
    notifyListeners();
  }

  /// Clear properties
  void clearProperties() {
    _properties.clear();
    notifyListeners();
  }

  /// Fetch property by ID
  Future<Map<String, dynamic>> fetchPropertyById(String id, String token) async {
    log("Fetching property details for ID: $id");
    log("Token being used: $token");

    if (id.isEmpty) {
      throw Exception("Property ID cannot be empty");
    }

    final response = await http.get(
      Uri.parse(
        "https://pct-backend-production-3ff6.up.railway.app/api/property/fetch?id=$id",
      ),
      headers: {
        'Content-Type': 'application/json',
        'x-access-token': token,
      },
    );

    log("Response status: ${response.statusCode}");
    log("Response body: ${response.body}");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body['success'] == true && body['data'] != null) {
        return body['data'];
      } else {
        throw Exception("Property not found");
      }
    } else {
      throw Exception("Failed to load property");
    }
  }
}
