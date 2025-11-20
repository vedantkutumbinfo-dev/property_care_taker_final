import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/addNewFlat_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/pgFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/pgRoomDisplay_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PGFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String pgName;

  const PGFlatDisplayListScreen({
    super.key,
    required this.propertyId,
    required this.pgName,
  });

  @override
  State<PGFlatDisplayListScreen> createState() => _PGFlatDisplayScreenState();
}

class _PGFlatDisplayScreenState extends State<PGFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> apartments = [];
  bool isLoading = true;

  List<String> get tabs {
    final all = apartments.length;
    final booked =
        apartments.where((f) => (f["tenants"] ?? []).isNotEmpty).length;
    final available =
        apartments.where((f) => (f["tenants"] ?? []).isEmpty).length;
    final notice = 0;

    return [
      "All ($all)",
      "Booked ($booked)",
      "Available ($available)",
      "Notice ($notice)",
    ];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    fetchFlats();
  }

  Future<void> fetchFlats() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      log("Token: $token");
      log("Property ID: ${widget.propertyId}");

      final url = Uri.parse(
        "${ApiConstants.fetchPGById}?id=${widget.propertyId}",
      );

      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
      );

      log("Status code: ${res.statusCode}");
      log("Response: ${res.body}");

      if (res.statusCode != 200) {
        setState(() => isLoading = false);
        return;
      }

      final Map<String, dynamic> body = jsonDecode(res.body);

      if (body['success'] != true || body['data'] == null) {
        setState(() => isLoading = false);
        return;
      }

      final pgData = body['data'];
      final List<dynamic> flats = pgData['flats'] ?? [];

      final List<Map<String, dynamic>> structuredList = [];

      for (final flat in flats) {
        String flatNumber = flat['flatNumber'].toString();
        String wing = flat['wing']?.toString() ?? "";

        // Check if this flat already exists
        final existingFlatIndex = structuredList.indexWhere(
          (f) => f["flatNumber"] == flatNumber && f["wing"] == wing,
        );

        // Convert room list
        List<Map<String, dynamic>> roomList =
            (flat['rooms'] ?? []).map<Map<String, dynamic>>((room) {
              return {
                "roomNumber": room['roomNumber'],
                "beds": room['beds'] ?? [],
              };
            }).toList();

        if (existingFlatIndex != -1) {
          // Flat already exists → append rooms
          structuredList[existingFlatIndex]["rooms"].addAll(roomList);
        } else {
          // Add new flat
          structuredList.add({
            "flatId": flat['_id'].toString(),
            "flatNumber": flatNumber,
            "flatType": flat['flatType'].toString(),
            "wing": wing,
            "rooms": roomList,
            "pgName": pgData['name'] ?? '',
            "pgAddress1": pgData['pgAddress1'] ?? '',
            "pgAddress2": pgData['pgAddress2'] ?? '',
            "ownerName": pgData['ownerName'] ?? '',
            "mobile": pgData['mobileNumber'] ?? '',
            "alternateMobile": pgData['altMoNo'] ?? '',
            "email": pgData['email'] ?? '',
            "ownerAddress": pgData['ownerAddress'] ?? '',
          });
        }
      }

      setState(() {
        apartments = structuredList;
        isLoading = false;
      });
    } catch (e) {
      log("Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  color: const Color(0xFF00A187),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        "${widget.pgName} (${apartments.length})",
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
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
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => PGAddFlatScreen(
                                    propertyId: widget.propertyId,
                                    propertyName: widget.pgName,
                                  ),
                            ),
                          );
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
                          "+ Flat",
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

                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1FB198),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF1FB198),
                  tabs: tabs.map((t) => Tab(text: t)).toList(),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child:
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : apartments.isEmpty
                          ? const Center(child: Text("No flats found"))
                          : ListView.builder(
                            itemCount: apartments.length,
                            itemBuilder: (context, index) {
                              final flat = apartments[index];
                              final rooms =
                                  (flat["rooms"] as List)
                                      .map(
                                        (room) =>
                                            Map<String, dynamic>.from(room),
                                      )
                                      .toList();

                              //---Navigates to the Flat info---
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => PGFlatTenentDetailsScreen(
                                            flatId: flat['flatId'],
                                            flatNumber: flat['flatNumber'],
                                            pgName: widget.pgName,
                                            rooms: rooms,
                                            flatData: flat,
                                            propertyId: widget.propertyId,
                                          ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            "${flat["wing"]} ${flat["flatNumber"]}",
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          Wrap(
                                            spacing: 8,
                                            children:
                                                rooms.map((roomData) {
                                                  final roomNumber =
                                                      roomData["roomNumber"]
                                                          .toString();
                                                  //---Navigates to rooms info---
                                                  return GestureDetector(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                _,
                                                              ) => PGRoomDetailsScreen(
                                                                flatId:
                                                                    flat['flatId'],
                                                                flatNumber:
                                                                    int.tryParse(
                                                                      flat['flatNumber']
                                                                          .toString(),
                                                                    ) ??
                                                                    0,
                                                                roomNumber:
                                                                    int.tryParse(
                                                                      roomNumber,
                                                                    ) ??
                                                                    0,
                                                                pgName:
                                                                    flat['pgName'],
                                                                rooms:
                                                                    roomData["beds"] ??
                                                                    [],
                                                              ),
                                                          settings:
                                                              RouteSettings(
                                                                arguments: flat,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 8,
                                                          ),
                                                      color:
                                                          const Color.fromRGBO(
                                                            22,
                                                            161,
                                                            99,
                                                            1,
                                                          ),
                                                      child: Text(
                                                        "R$roomNumber",
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                          ),
                                        ],
                                      ),
                                    ),

                                    if (index != apartments.length - 1)
                                      const Divider(
                                        color: Colors.black26,
                                        thickness: 1,
                                      ),
                                  ],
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
