import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/PGDetails_screen.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Dashboard/houseDetails_Screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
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
  final List<String> tabs = ["All", "Apartment", "House", "PG"];

  /// Add property to backend
  Future<Map<String, dynamic>?> addPropertyToBackend(
    Map<String, dynamic> propertyData,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      log("No token found");
      return null;
    }

    final response = await http.post(
      Uri.parse(
        'https://pct-backend-production-3ff6.up.railway.app/api/property/add',
      ),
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

  /// Fetch properties for logged-in user
  Future<void> fetchUserProperties() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    //final propertyId = prefs.getString('propertyId');

    String? token = prefs.getString('token');
    log("Token fetched for property fetch: $token");

    if (token == null || token.isEmpty) {
      log("No token found in SharedPreferences while fetching properties");
      return;
    }

    final response = await http.post(
      Uri.parse(
        'https://pct-backend-production-3ff6.up.railway.app/api/property/fetch-all',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'x-access-token': token,
      },
    );

    Map<String, String> _mapProperty(Map e) {
      final propertyType = (e['propertyType'] ?? '').toString();
      final type =
          propertyType.toLowerCase() == 'appartment'
              ? 'Apartment'
              : propertyType;
      final units = (e['details'] is List) ? (e['details'] as List).length : 0;

      return {
        'name': e['name']?.toString() ?? '',
        'type': type,
        'units': units.toString(),
        // use '_id' if your API returns that
        'propertyId': e['_id']?.toString() ?? e['id']?.toString() ?? '',
      };
    }

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      log("Fetched properties successfully: $body");

      if (body['success'] == true && body['data'] != null) {
        final data = body['data'];
        final List<Map<String, String>> mappedList = [];

        if (data is List) {
          // When API returns a list
          for (var e in data) {
            mappedList.add(_mapProperty(e));
          }
        } else if (data is Map) {
          // When API returns a single object
          mappedList.add(_mapProperty(data));
        }

        context.read<PropertyProvider>().setProperties(mappedList);
      }
    } else {
      log("Error fetching properties: ${response.body}");
    }
  }
  /*
  Future<void> fetchUserProperties() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString('token');
  String? brokerId = prefs.getString('id'); // logged-in broker's id

  if (token == null || token.isEmpty || brokerId == null) {
    log("Missing token or brokerId while fetching properties");
    return;
  }

  try {
    final response = await http.post(
      Uri.parse(
        'https://pct-backend-production-c6ed.up.railway.app/api/property/fetch-all',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'x-access-token': token,
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      log("Fetched properties successfully: $body");

      if (body['success'] == true && body['data'] != null) {
        final List<dynamic> allProperties = body['data'];

        //  Filter only properties of this broker
        final brokerProperties = allProperties.where((e) {
          return e['brokerId']?.toString() == brokerId;
        }).toList();

        // Map to your required format
        final mappedList = brokerProperties.map<Map<String, String>>((e) {  
          final propertyType = (e['propertyType'] ?? '').toString();
          final type = propertyType.toLowerCase() == 'appartment'
              ? 'Apartment'
              : propertyType;
          final units = (e['details'] is List) ? (e['details'] as List).length : 0;

          return {
            'name': e['name']?.toString() ?? '',
            'type': type,
            'units': units.toString(),
            'propertyId': e['id']?.toString() ?? '',
          };
        }).toList();

        context.read<PropertyProvider>().setProperties(mappedList);
      }
    } else {
      log("Error fetching properties: ${response.body}");
    }
  } catch (err) {
    log("Exception fetching properties: $err");
  }
}
*/

  @override
  void initState() {
    super.initState();
    fetchUserProperties();
    if (widget.newProperty != null) {
      Future.microtask(() {
        context.read<PropertyProvider>().addProperty(
          widget.newProperty!.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        );
      });
    }
  }

  /// Filtered list based on selected tab
  List<Map<String, String>> get filteredProperties {
    final all = context.watch<PropertyProvider>().properties;
    if (_selectedTabIndex == 0) {
      return all
          .map((prop) => prop.map((k, v) => MapEntry(k, v.toString())))
          .toList();
    }
    String selectedType = tabs[_selectedTabIndex];
    return all
        .where(
          (prop) => prop['type']?.toLowerCase() == selectedType.toLowerCase(),
        )
        .map((prop) => prop.map((k, v) => MapEntry(k, v.toString())))
        .toList();
  }

  /// Count for each category
  Map<String, int> get categoryCounts {
    final all = context.watch<PropertyProvider>().properties;
    return {
      "All": all.length,
      "Apartment":
          all.where((e) => e['type']?.toLowerCase() == 'apartment').length,
      "House": all.where((e) => e['type']?.toLowerCase() == 'house').length,
      "PG": all.where((e) => e['type']?.toLowerCase() == 'pg').length,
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
            /// Bottom decorative image
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 430,
                //fit: BoxFit.cover,
              ),
            ),
            Column(
              children: [
                Builder(
                  builder:
                      (context) => Container(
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
                            final addedProp = await addPropertyToBackend(
                              newProperty,
                            );
                            if (addedProp != null) {
                              context.read<PropertyProvider>().addProperty(
                                addedProp.map(
                                  (k, v) => MapEntry(k, v?.toString() ?? ''),
                                ),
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
                              final type = (item['type'] ?? '').toLowerCase();
                              log(
                                'Tapped property item: '
                                'name=${item['name']}, '
                                'type=${item['type']}, '
                                'propertyId=${item['propertyId']}',
                              );

                              if (type == 'apartment') {
                                Navigator.of(
                                  context,
                                  rootNavigator: false,
                                ).push(
                                  MaterialPageRoute(
                                    builder:
                                        (_) => ApartmentFlatDisplayListScreen(
                                          propertyId: item['propertyId'] ?? '',
                                          propertyName: item['name'] ?? '',
                                        ),
                                  ),
                                );
                              } else if (type == 'pg') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => PGDetailsScreen(PGData: item),
                                  ),
                                );
                              } else if (type == 'house') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) =>
                                            HouseDetailsScreen(HouseData: item),
                                  ),
                                );
                              }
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
                                //color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                // boxShadow: [
                                //   BoxShadow(
                                //     color: Colors.black.withOpacity(0.05),
                                //     blurRadius: 4,
                                //     offset: const Offset(0, 2),
                                //   ),
                                // ],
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
    );
  }
}
