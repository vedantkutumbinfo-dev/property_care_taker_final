import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/Demo_Screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/addTenant_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class TenantsListScreen extends StatefulWidget {
  final Map<String, dynamic>? newProperty;
  const TenantsListScreen({super.key, this.newProperty});

  @override
  State<TenantsListScreen> createState() => TenantsListScreenState();
}

class TenantsListScreenState extends State<TenantsListScreen> {
  int _selectedTabIndex = 0;
  final List<String> tabs = ["All", "Apartment", "House", "PG"];

  List<Map<String, dynamic>> tenantsList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    log("[initState] TenantsListScreen initialized");
    fetchTenants();
  }

  Future<void> fetchTenants() async {
  try {
    setState(() => isLoading = true);
    log("[fetchTenants] Started fetching tenants...");

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    log("Retrieved token: ${token != null ? '${token.substring(0, 10)}...' : ' No token found'}");


    final brokerId = await UserPreferences.getUserId();

    final url = Uri.parse("${ApiConstants.fetchAllBrokerById}?brokerId=$brokerId");
    log("API Endpoint: $url");
    log("API Endpoint with Broker ID: $url");

    final headers = {
      "Content-Type": "application/json",
      if (token != null) 'x-access-token': token,
    };
    log("Headers: $headers");


    final response = await http.post(url, headers: headers);

    log("Response status code: ${response.statusCode}");
    log("Raw response body: ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      log("Decoded response successfully");
      log("Keys in response: ${data.keys.toList()}");

      if (data['success'] == true && data['data'] != null && data['data'] is List) {
        tenantsList = List<Map<String, dynamic>>.from(data['data']);
        log("Loaded ${tenantsList.length} tenants successfully");

        if (tenantsList.isNotEmpty) {
          log("Sample tenant/property: ${tenantsList.first}");
        }
      } else {
        log("Unexpected response structure — no 'data' list found");
        tenantsList = [];
      }
    } else {
      log("Failed to load tenants: Status ${response.statusCode}");
      log("Response body: ${response.body}");
    }
  } catch (e, st) {
    log("Exception while fetching tenants: $e");
    log("StackTrace: $st");
  } finally {
    setState(() => isLoading = false);
    log("[fetchTenants] Completed — isLoading set to false");
  }
}


  List<Map<String, dynamic>> get filteredProperties {
    log("[Filter] Current tab: ${tabs[_selectedTabIndex]}");
    if (_selectedTabIndex == 0) {
      log("Returning all tenants (${tenantsList.length})");
      return tenantsList;
    }

    String selectedType = tabs[_selectedTabIndex];
    final filtered = tenantsList
        .where((prop) =>
            (prop['type'] ?? '').toLowerCase() == selectedType.toLowerCase())
        .toList();

    log("Found ${filtered.length} tenants under '$selectedType'");
    return filtered;
  }

  Map<String, int> get categoryCounts {
    final counts = {
      "All": tenantsList.length,
      "Apartment": tenantsList
          .where((e) => (e['type'] ?? '').toLowerCase() == 'apartment')
          .length,
      "House": tenantsList
          .where((e) => (e['type'] ?? '').toLowerCase() == 'house')
          .length,
      "PG": tenantsList
          .where((e) => (e['type'] ?? '').toLowerCase() == 'pg')
          .length,
    };

    log("Category counts: $counts");
    return counts;
  }

  /*@override
  Widget build(BuildContext context) {
    log("[Build] TenantsListScreen building...");
    final properties = filteredProperties;
    log("Building UI with ${properties.length} visible tenants");

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Header
                  Container(
                    alignment: Alignment.center,
                    width: double.infinity,
                    color: const Color.fromRGBO(31, 177, 152, 1),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: const Text(
                      'TENANT LIST',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Search + Add Tenant
                  Container(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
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
                            log("[+ Tenant] Button tapped — navigating to AddTenantScreen");
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddTenantScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D3E50),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6)),
                          ),
                          child: const Text(
                            "+ Tenant",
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

                  // Tabs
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
                          onTap: () {
                            log("[Tab Switch] Changed to: ${tabs[index]}");
                            setState(() => _selectedTabIndex = index);
                          },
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
                                    color: selected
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

                  // Tenant List
                  Expanded(
                    child: tenantsList.isEmpty
                        ? const Center(
                            child: Text(
                              "No tenants found",
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: properties.length,
                            padding: const EdgeInsets.only(bottom: 16),
                            itemBuilder: (context, index) {
                              final item = properties[index];
                              log("Rendering tenant #$index: ${item['name'] ?? 'Unnamed'}");

                              return Column(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      final type =
                                          (item['type'] ?? '').toLowerCase();
                                      log("Tenant tapped: ${item['name'] ?? 'Unknown'} | Type: $type");

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => TenantDetailsScreen(tenant: item),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundImage: item['image'] !=
                                                        null
                                                    ? NetworkImage(item['image'])
                                                    : const AssetImage(
                                                            "assets/images/profilePic.png")
                                                        as ImageProvider,
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                item['name'] ?? 'No Name',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color.fromRGBO(
                                                  80, 87, 122, 1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              "Booked",
                                              style: TextStyle(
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
      ),
    );
  }
}*/
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          Container(
            alignment: Alignment.center,
            width: double.infinity,
            color: const Color.fromRGBO(31, 177, 152, 1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Text(
              'TENANT LIST',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                "Coming Soon",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}}