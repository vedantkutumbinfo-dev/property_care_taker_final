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
import 'package:property_care_taker/Dashboard/home_Screen.dart';

class PropertyListScreen extends StatefulWidget {
  final Map<String, dynamic>? newProperty;
  const PropertyListScreen({super.key, this.newProperty});

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  int _selectedTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final List<String> tabs = ["All", "Appartment", "House", "PG"];

  /// -------------------- ADD PROPERTY (UNCHANGED) --------------------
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

  /// -------------------- 🔴 DELETE PROPERTY (ADDED) --------------------
  Future<bool> deletePropertyFromBackend(
    String propertyId,
    String propertyType,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    String url;

    if (propertyType.toLowerCase() == "house") {
      url = "${ApiConstants.deleteHouse}?id=$propertyId";
    } else if (propertyType.toLowerCase() == "pg") {
      url = "${ApiConstants.deletePG}?id=$propertyId";
    } else {
      url = "${ApiConstants.deleteProperty}?id=$propertyId";
    }

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["success"] == true;
      }

      return false;
    } catch (e) {
      log("Delete exception: $e");
      return false;
    }
  }

  /// 🔴 EDIT PROPERTY NAME (MATCHES BACKEND)
  Future<bool> editPropertyNameBackend(
    String propertyId,
    String newName,
    String propertyType,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    String url;
    Map<String, dynamic> bodyData = {};

    if (propertyType.toLowerCase() == "house") {
      url = ApiConstants.editHouseName;
      bodyData = {"appartmentId": propertyId, "name": newName};
    } else if (propertyType.toLowerCase() == "pg") {
      url = ApiConstants.editPGName;
      bodyData = {
        "pgId": propertyId, // 🔥 IMPORTANT FIX
        "name": newName,
      };
    } else {
      url = ApiConstants.editApartmentName;
      bodyData = {"appartmentId": propertyId, "name": newName};
    }

    final response = await http.put(
      Uri.parse(url),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(bodyData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }

    return false;
  }

  /// -------------------- FETCH PROPERTIES (UNCHANGED) --------------------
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
        body: jsonEncode({"isAll": false, "userId": userId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["success"] == true && data["data"] != null) {
          final List<dynamic> rawList = data["data"];

          final properties =
              rawList.map<Map<String, dynamic>>((e) {
                return {
                  'id': e['id'] ?? '',
                  'name': e['name'] ?? '',
                  'type': e['propertyType'] ?? '',
                  'units': e['count'] ?? 0,
                  'userId': e['userId'] ?? '',
                };
              }).toList();

          context.read<PropertyProvider>().setProperties(properties);
        }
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

  /// -------------------- FILTER LOGIC (UNCHANGED) --------------------
  List<Map<String, dynamic>> get filteredProperties {
    final all = context.watch<PropertyProvider>().properties;

    return all.where((prop) {
      final matchesTab =
          _selectedTabIndex == 0 ||
          prop['type']?.toString().toLowerCase() ==
              tabs[_selectedTabIndex].toLowerCase();

      final matchesSearch =
          prop['name']?.toString().toLowerCase().contains(_searchQuery) ??
          false;

      return matchesTab && matchesSearch;
    }).toList();
  }

  /// -------------------- COUNT LOGIC (UNCHANGED) --------------------
  Map<String, int> get categoryCounts {
    final all = context.watch<PropertyProvider>().properties;
    return {
      "All": all.length,
      "Appartment":
          all
              .where((e) => e['type']?.toString().toLowerCase() == 'appartment')
              .length,
      "House":
          all
              .where((e) => e['type']?.toString().toLowerCase() == 'house')
              .length,
      "PG":
          all.where((e) => e['type']?.toString().toLowerCase() == 'pg').length,
    };
  }

  /// -------------------- BOTTOM SHEET (UI UNCHANGED, LOGIC ADDED) --------------------
  void _showPropertyOptions(
    BuildContext context,
    Map<String, dynamic> property,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text("Edit Property"),
                onTap: () async {
                  Navigator.pop(context);

                  final controller = TextEditingController(
                    text: property['name'] ?? "",
                  );

                  final newName = await showDialog<String>(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text("Edit Property Name"),
                          content: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText: "Enter property name",
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(
                                    context,
                                    controller.text.trim(),
                                  ),
                              child: const Text("Save"),
                            ),
                          ],
                        ),
                  );

                  if (newName != null && newName.isNotEmpty) {
                    final confirmEdit = await showDialog<bool>(
                      context: context,
                      builder:
                          (_) => AlertDialog(
                            title: const Text("Confirm Update"),
                            content: const Text(
                              "Are you sure you want to update the apartment name?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text("Yes, Update"),
                              ),
                            ],
                          ),
                    );

                    if (confirmEdit == true) {
                      final success = await editPropertyNameBackend(
                        property['id'],
                        newName,
                        property['type'],
                      );

                      if (success) {
                        // 🔄 Refresh updated data
                        await fetchUserProperties();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Property updated successfully"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Delete Property"),
                onTap: () async {
                  Navigator.pop(context);

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text("Delete Property"),
                          content: const Text(
                            "Are you sure you want to delete this property?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                  );

                  if (confirm == true) {
                    final success = await deletePropertyFromBackend(
                      property['id'],
                      property['type'], // 👈 IMPORTANT
                    );

                    if (success) {
                      context.read<PropertyProvider>().removeProperty(
                        property['id'],
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Property deleted successfully"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// -------------------- UI (100% UNCHANGED) --------------------
  @override
  Widget build(BuildContext context) {
    final properties = filteredProperties;
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        return false;
      },
      child: Scaffold(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                            child: Row(
                              children: [
                                const Icon(Icons.search, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value.toLowerCase();
                                      });
                                    },
                                    decoration: const InputDecoration(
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
                              final addedProp = await addPropertyToBackend(
                                newProperty,
                              );
                              if (addedProp != null) {
                                context.read<PropertyProvider>().addProperty(
                                  addedProp,
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D3E50),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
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
                          onTap:
                              () => setState(() => _selectedTabIndex = index),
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
                                    color:
                                        selected
                                            ? const Color(0xFF27B89D)
                                            : Colors.grey,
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
                                final type =
                                    (item['type'] ?? '')
                                        .toString()
                                        .toLowerCase();

                                if (type == 'appartment') {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (_) => ApartmentFlatDisplayListScreen(
                                            propertyId: item['id'] ?? '',
                                            propertyName: item['name'] ?? '',
                                          ),
                                    ),
                                  );
                                } else if (type == 'house') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => HouseFlatDisplayListScreen(
                                            propertyId: item['id'] ?? '',
                                            houseName: item['name'] ?? '',
                                          ),
                                    ),
                                  );
                                } else if (type == 'pg') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => PGFlatDisplayListScreen(
                                            propertyId: item['id'] ?? '',
                                            pgName: item['name'] ?? '',
                                          ),
                                    ),
                                  );
                                }
                              },
                              onLongPress: () {
                                _showPropertyOptions(context, item);
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item['name'] ?? 'No Name',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color.fromRGBO(
                                          80,
                                          87,
                                          122,
                                          1,
                                        ),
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
      ),
    );
  }
}
