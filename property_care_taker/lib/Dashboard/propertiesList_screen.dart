import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/houseFlatDisplayList_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/pgFlatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PropertyListScreen extends StatefulWidget {
  final Map<String, dynamic>? newProperty;
  const PropertyListScreen({super.key, this.newProperty});

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  int _selectedTabIndex = 0;
  final List<String> tabs = ["All", "Appartment", "House", "PG"];

  /// Add property to backend
  Future<Map<String, dynamic>?> addPropertyToBackend(
    Map<String, dynamic> propertyData,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      log("No token found");
      return null;
    }

    final response = await http.post(
       Uri.parse(ApiConstants.addProperty),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'x-access-token': token,
      },
      body: jsonEncode(propertyData),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      log("Property added: $body");
      return body['data'];
    } else {
      log("Error adding property: ${response.body}");
      return null;
    }
  }

  /// Fetch properties for logged-in broker
  Future<void> fetchUserProperties() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId');

    if (token == null || userId == null) {
      log("Missing token or brokerId");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.fetchAllProperties),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode({
          "isAll": false,
          "userId": userId,
        }),
      );

      log("Status Code: ${response.statusCode}");
      log("Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["success"] == true && data["data"] != null) {
          final List<dynamic> rawList = data["data"];

          final properties = rawList.map<Map<String, dynamic>>((e) {
            return {
              'id': e['id'] ?? '',
              'name': e['name'] ?? '',
              'type': e['propertyType'] ?? '',
              'units': e['count'] ?? 0,
              'userId': e['userId'] ?? '',
            };
          }).toList();

          context.read<PropertyProvider>().setProperties(properties);
          log("Fetched ${properties.length} properties for broker $userId");
        } else {
          log("Failed: ${data["message"]}");
        }
      } else {
        log("Error: ${response.body}");
      }
    } catch (e) {
      log("Exception fetching properties: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUserProperties();
    if (widget.newProperty != null) {
      Future.microtask(() {
        context.read<PropertyProvider>().addProperty(widget.newProperty!);
      });
    }
  }

  /// Filtered list based on selected tab
  List<Map<String, dynamic>> get filteredProperties {
    final all = context.watch<PropertyProvider>().properties;
    if (_selectedTabIndex == 0) return all;

    final selectedType = tabs[_selectedTabIndex];
    return all.where((prop) => prop['type']?.toString().toLowerCase() == selectedType.toLowerCase()).toList();
  }

  /// Count for each category
  Map<String, int> get categoryCounts {
    final all = context.watch<PropertyProvider>().properties;
    return {
      "All": all.length,
      "Appartment": all.where((e) => e['type']?.toString().toLowerCase() == 'appartment').length,
      "House": all.where((e) => e['type']?.toString().toLowerCase() == 'house').length,
      "PG": all.where((e) => e['type']?.toString().toLowerCase() == 'pg').length,
    };
  }

  @override
  Widget build(BuildContext context) {
    final properties = filteredProperties;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 430,
              ),
            ),
            Column(
              children: [
                Container(
                  alignment: Alignment.center,
                  width: double.infinity,
                  color: const Color.fromRGBO(31, 177, 152, 1),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: const Text(
                    'PROPERTY LIST',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, color: Colors.grey),
                              SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: "Search",
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () async {
                          final newProperty = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddPropertyScreen(),
                            ),
                          );
                          if (newProperty != null) {
                            final addedProp = await addPropertyToBackend(newProperty);
                            if (addedProp != null) {
                              context.read<PropertyProvider>().addProperty(addedProp);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D3E50),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          "+ Property",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 12),
                    itemCount: tabs.length,
                    itemBuilder: (context, index) {
                      final selected = _selectedTabIndex == index;
                      final count = categoryCounts[tabs[index]] ?? 0;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedTabIndex = index),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${tabs[index]} ($count)",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: selected ? const Color(0xFF27B89D) : Colors.grey,
                                ),
                              ),
                              if (selected)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  height: 2,
                                  width: 20,
                                  color: const Color(0xFF27B89D),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: ListView.builder(
                    itemCount: properties.length,
                    padding: const EdgeInsets.only(bottom: 16),
                    itemBuilder: (context, index) {
                      final item = properties[index];
                      return Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              final type = (item['type'] ?? '').toString().toLowerCase();
                              log('Tapped property item: name=${item['name']}, type=${item['type']}, id=${item['id']}');

                              if (type == 'appartment') {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ApartmentFlatDisplayListScreen(
                                      propertyId: item['id'] ?? '',
                                      propertyName: item['name'] ?? '',
                                    ),
                                  ),
                                );
                              }else if (type == 'house') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => HouseFlatDisplayListScreen(
                                      propertyId: item['id'] ?? '',
                                      houseName: item['name'] ?? '',
                                  ),
                                ),
                                );
                              }else if (type == 'pg') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PGFlatDisplayListScreen(
                                      propertyId: item['id'] ?? '',
                                      pgName: item['name'] ?? '',
                                      ),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item['name'] ?? 'No Name',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color.fromRGBO(80, 87, 122, 1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      "${item['units'] ?? 0} units",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(
                            thickness: 1,
                            color: Color.fromRGBO(133, 133, 133, 1),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
