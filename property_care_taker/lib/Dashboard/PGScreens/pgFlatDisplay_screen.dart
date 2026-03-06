import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/AddRoom.dart';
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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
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

    _tabController = TabController(length: 4, vsync: this)..addListener(() {
      setState(() {});
    });

    fetchFlats();
  }

  List<Map<String, dynamic>> get filteredFlats {
    List<Map<String, dynamic>> baseList;

    switch (_tabController.index) {
      case 1: // Booked (at least one non-available room)
        baseList =
            apartments.where((flat) {
              final rooms = List<Map<String, dynamic>>.from(
                flat["rooms"] ?? [],
              );
              return rooms.any((r) => r["status"] != "Available");
            }).toList();
        break;

      case 2: // Available (all rooms available)
        baseList =
            apartments.where((flat) {
              final rooms = List<Map<String, dynamic>>.from(
                flat["rooms"] ?? [],
              );
              return rooms.every((r) => r["status"] == "Available");
            }).toList();
        break;

      case 3: // Notice (none for PG)
        baseList = [];
        break;

      default:
        baseList = apartments;
    }

    if (_searchQuery.isEmpty) return baseList;

    return baseList.where((flat) {
      final flatNumber = flat["flatNumber"]?.toString().toLowerCase() ?? "";
      final wing = flat["wing"]?.toString().toLowerCase() ?? "";

      final combined = "$wing$flatNumber";
      final search = _searchQuery.replaceAll(" ", "").toLowerCase();

      return flatNumber.contains(search) ||
          wing.contains(search) ||
          combined.contains(search);
    }).toList();
  }

  Future<void> deleteRoom(String flatId, String roomId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await http.put(
        Uri.parse(ApiConstants.removeRoom), // baseUrl + /remove-room
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
        body: jsonEncode({
          "pgId": widget.propertyId,
          "flatId": flatId,
          "roomId": roomId,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        fetchFlats(); // refresh list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Room deleted successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Delete failed")),
        );
      }
    } catch (e) {
      log("Delete room error: $e");
    }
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

      final List<Map<String, dynamic>> structuredList =
          flats.map<Map<String, dynamic>>((flat) {
            return {
              "flatId": flat['_id'].toString(),
              "flatNumber": flat['flatNumber'].toString(),
              "flatType": flat['flatType'],
              "wing": flat['wing'] ?? "",
              "rooms":
                  (flat['rooms'] ?? []).map<Map<String, dynamic>>((room) {
                    return {
                      "_id": room['_id'],
                      "roomNumber": room['roomNumber'],
                      "beds": room['beds'] ?? [],
                      "status": room['status'], // 🔥 REQUIRED
                    };
                  }).toList(),
              "pgName": pgData['name'],
              "pgAddress1": pgData['pgAddress1'],
              "pgAddress2": pgData['pgAddress2'],
              "ownerName": pgData['ownerName'],
              "mobile": pgData['mobileNumber'],
              "alternateMobile": pgData['altMoNo'],
              "email": pgData['email'],
              "ownerAddress": pgData['ownerAddress'],
            };
          }).toList();

      setState(() {
        apartments = structuredList;
        isLoading = false;
      });
    } catch (e) {
      log("Error: $e");
      setState(() => isLoading = false);
    }
  }

  Widget flatRow(Map<String, dynamic> flat) {
    final rooms = List<Map<String, dynamic>>.from(flat['rooms'] ?? []);

    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => PGFlatDetailsAddRoomScreen(
                      pgId: widget.propertyId,
                      flatData: flat,
                    ),
              ),
            );

            if (result == true) {
              fetchFlats(); // 🔥 THIS IS THE KEY
            }
          },

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // LEFT BAR
                Container(width: 4, height: 36, color: Colors.indigo),
                const SizedBox(width: 10),

                // FLAT NUMBER
                SizedBox(
                  width: 60,
                  child: Text(
                   // "Flat  ${flat['wing']} ${flat['flatNumber']}",
                   " ${flat['wing']} ${flat['flatNumber']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),

                // ROOMS
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        rooms.map((room) {
                          final isAvailable = room['status'] == "Available";

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,

                            // 👉 Normal Tap → Open Room
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => PGRoomDetailsScreen(
                                        pgId: widget.propertyId,
                                        pgName: widget.pgName,
                                        flatId: flat['flatId'],
                                        flatNumber: int.parse(
                                          flat['flatNumber'].toString(),
                                        ),
                                        roomId: room['_id'],
                                        roomNumber: room['roomNumber'],
                                        flatData: flat,
                                      ),
                                ),
                              );
                            },

                            // 🔥 Long Press → Show Delete Dialog
                            onLongPress: () {
                              showDialog(
                                context: context,
                                builder:
                                    (context) => AlertDialog(
                                      title: const Text("Delete Room"),
                                      content: Text(
                                        "Are you sure you want to delete Room ${room['roomNumber']}?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            Navigator.pop(context);
                                            await deleteRoom(
                                              flat['flatId'],
                                              room['_id'],
                                            );
                                          },
                                          child: const Text(
                                            "Delete",
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                              );
                            },

                            child: Container(
                              width: 36,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    room['status'] == "Available"
                                        ? Colors.green
                                        : Colors.green.shade400,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                "R${room['roomNumber']}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// ✅ DIVIDER BETWEEN FLATS
        const Divider(height: 1, thickness: 1, color: Colors.black26),
      ],
    );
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
                          child: Row(
                            children: [
                              Icon(Icons.search, color: Colors.grey),
                              SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (value) {
                                    setState(() {
                                      _searchQuery = value.toLowerCase();
                                    });
                                  },
                                  decoration: const InputDecoration(
                                    hintText: "Search Flat Number",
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
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => PGAddFlatScreen(
                                    propertyId: widget.propertyId,
                                    propertyName: widget.pgName,
                                  ),
                            ),
                          );

                          if (result == true) {
                            fetchFlats(); // 🔥 REQUIRED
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
                          : Builder(
                            builder: (context) {
                              final list = filteredFlats;

                              return ListView.builder(
                                itemCount: list.length,
                                itemBuilder: (context, index) {
                                  final flat = list[index];
                                  return flatRow(flat);
                                },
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
