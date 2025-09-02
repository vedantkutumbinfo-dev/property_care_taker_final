/*import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatTenentDetails_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenentDetailsLedger_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';

class ApartmentFlatDisplayListScreen extends StatefulWidget {
  const ApartmentFlatDisplayListScreen({super.key});

  @override
  State<ApartmentFlatDisplayListScreen> createState() =>
      _ApartmentFlatDisplayListScreenState();
}

class _ApartmentFlatDisplayListScreenState
    extends State<ApartmentFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> tabs = [
    "All (50)",
    "Booked (35)",
    "Available (15)",
    "Notice (05)",
  ];
  final List<Map<String, dynamic>> apartments = [
    {
      "flat": "F 101",
      "tenants": ["Rajat Shahu"],
    },
    {"flat": "F 103", "tenants": []},
    {
      "flat": "F 104",
      "tenants": ["Ranjeet", "Akash"],
    },
    {"flat": "F 105", "tenants": []},
    {"flat": "F 201", "tenants": []},
    {
      "flat": "F 202",
      "tenants": ["Arjun"],
    },
    {
      "flat": "F 204",
      "tenants": ["Mahesh"],
    },
    {"flat": "F 303", "tenants": []},
    {
      "flat": "F 305",
      "tenants": ["Sanjay"],
    },
    {
      "flat": "F 402",
      "tenants": ["Teenali"],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1FB198),
        title: const Text("PAWANSUT APARTMENT (50)"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          /// Bottom background image
          Align(
            alignment: Alignment.bottomCenter,
            child: Image.asset(
              'assets/images/addProperty.png',
              height: 180,
              fit: BoxFit.contain,
            ),
          ),

          /// Main column content
          Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  height: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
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

              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF1FB198),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFF1FB198),
                tabs: tabs.map((t) => Tab(text: t)).toList(),
              ),
              const SizedBox(height: 8),

              // List (scrollable)
              Expanded(
                child: ListView.builder(
                  itemCount: apartments.length,
                  itemBuilder: (context, index) {
                    final flat = apartments[index]["flat"];
                    final tenants = List<String>.from(
                      apartments[index]["tenants"],
                    );
                    return Container(
                      color: Colors.white,
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => FlatTenentDetailsScreen(
                                    // flatNumber: flat,
                                    // tenants: tenants,
                                  ),
                            ),
                          );
                        },
                        title: Text(
                          flat,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        trailing:
                            tenants.isNotEmpty
                                ? Wrap(
                                  spacing: 6,
                                  children:
                                      tenants.map((t) {
                                        return GestureDetector(
                                          onTap: () {
                                            // Handle click for this specific tenant name
                                            print("Tapped on $t");
                                            // Example: navigate to details screen
                                            Navigator.push(context, MaterialPageRoute(
                                              builder: (context) => TenantDetailsScreen(),
                                            ));
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade700,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              t,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                )
                                : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
*/
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatTenentDetails_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenentDetailsLedger_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApartmentFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String propertyName;
  
  const ApartmentFlatDisplayListScreen({super.key, required this.propertyId, required this.propertyName});

  @override
  State<ApartmentFlatDisplayListScreen> createState() =>
      _ApartmentFlatDisplayListScreenState();
}

class _ApartmentFlatDisplayListScreenState
    extends State<ApartmentFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> tabs = [
    "All ()",
    "Booked ()",
    "Available ()",
    "Notice ()",
  ];
  
  List<Map<String, dynamic>> apartments = [];
  bool isLoading = true;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    fetchFlats();
  }

  Future<void> fetchFlats() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    log("Token used for request: $token");
    log("Fetching flats for property ID: ${widget.propertyId}");

    final res = await http.get(
      Uri.parse(
        'https://pct-backend-production-c6ed.up.railway.app/api/property/fetch?id=${widget.propertyId}',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'x-access-token': token,
      },
    );

    log("Status code: ${res.statusCode}");
    log("Raw response body: ${res.body}");

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      log("Decoded response body: $body");

      if (body['success'] == true && body['data'] != null) {
        log("Success from API. Data: ${body['data']}");

        final flats = body['data']['flats'] ?? body['data']['details'] ?? [];
        log("Flats array from response: $flats");

        setState(() {
          apartments = List<Map<String, dynamic>>.from(
            flats.map((f) => {
                  "flat": f['flatNumber'] ?? '',
                }),
          );
          isLoading = false;
        });

        log("Apartments list in state: $apartments");
      } else {
        log("API returned success=false or data=null");
      }
    } else {
      log("Request failed with status: ${res.statusCode}");
    }
  } catch (e, stack) {
    log("Error fetching flats: $e");
    setState(() => isLoading = false);
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      //Text("${widget.propertyName} (${apartments.length})"),
      body: SafeArea(
        child: Stack(
          children: [
            
            /// Bottom background image
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 180,
                fit: BoxFit.contain,
              ),
            ),
        
            /// Main column content
            Column(
              children: [
                Builder(
              builder:
                  (context) => Container(
                    color: const Color(0xFF00A187),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          FlatTenentDetailsScreen(),
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),
        
                        // Title (centered)
                        Text("${widget.propertyName} (${apartments.length})",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    height: 45,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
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
        
                // Tabs
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1FB198),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF1FB198),
                  tabs: tabs.map((t) => Tab(text: t)).toList(),
                ),
                const SizedBox(height: 8),
        
                // List (scrollable)
                Expanded(
                  child: ListView.builder(
                    itemCount: apartments.length,
                    itemBuilder: (context, index) {
                      final flat = apartments[index]["flat"];
                      final tenants = List<String>.from(
                        apartments[index]["tenants"],
                      );
                      return Container(
                        color: Colors.white,
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => FlatTenentDetailsScreen(
                                      // flatNumber: flat,
                                      // tenants: tenants,
                                    ),
                              ),
                            );
                          },
                          title: Text(
                            flat,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          trailing:
                              tenants.isNotEmpty
                                  ? Wrap(
                                    spacing: 6,
                                    children:
                                        tenants.map((t) {
                                          return GestureDetector(
                                            onTap: () {
                                              // Handle click for this specific tenant name
                                              print("Tapped on $t");
                                              // Example: navigate to details screen
                                              Navigator.push(context, MaterialPageRoute(
                                                builder: (context) => TenantDetailsScreen(),
                                              ));
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade700,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                t,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                  )
                                  : null,
                        ),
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
