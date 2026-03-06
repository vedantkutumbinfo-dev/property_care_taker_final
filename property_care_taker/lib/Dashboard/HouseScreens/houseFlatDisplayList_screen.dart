import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/HouseScreens/AddFlat.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/HouseTenantDetail_Screen.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/Houseviewflat.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/houseFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String houseName;

  const HouseFlatDisplayListScreen({
    super.key,
    required this.propertyId,
    required this.houseName,
  });

  @override
  State<HouseFlatDisplayListScreen> createState() =>
      _HouseFlatDisplayListScreenState();
}

class _HouseFlatDisplayListScreenState extends State<HouseFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();

  List<Map<String, dynamic>> get filteredFlats {
    if (_searchQuery.isEmpty) return apartments;

    return apartments.where((flat) {
      final flatNumber = flat["flatNumber"]?.toString().toLowerCase() ?? "";

      return flatNumber.contains(_searchQuery);
    }).toList();
  }

  Widget buildTenantChips(Map<String, dynamic> flat) {
    final List<Widget> chips = [];

    if (flat["noticeTenentId"] != null) {
      final tenant = flat["noticeTenentId"];
      chips.add(
        _tenantChipClickable(
          name: tenant["name"] ?? "Notice",
          color: Colors.orange,
          tenantId: tenant["_id"],
          flat: flat,
        ),
      );
    }

    if (flat["bookedTenentId"] != null) {
      final tenant = flat["bookedTenentId"];
      chips.add(
        _tenantChipClickable(
          name: tenant["name"] ?? "Notice",
          color: Colors.grey,
          tenantId: tenant["_id"],
          flat: flat,
        ),
      );
    }

    if (chips.isEmpty) {
      chips.add(_tenantChip("Available", const Color(0xFF1FB198)));
    }

    return Wrap(spacing: 6, children: chips);
  }

  Widget _tenantChipClickable({
    required String name,
    required Color color,
    required String tenantId,
    required Map<String, dynamic> flat,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => HouseTenantDetailsScreen(
                  tenantId: tenantId,
                  flatData: flat, // 👈 PASS COMPLETE FLAT
                ),
          ),
        );
      },

      onLongPress: () {
        _showTenantOnlyOptions(flat);
      },
      child: _tenantChip(name, color),
    );
  }

  Widget _tenantChip(String name, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  late TabController _tabController;

  List<Map<String, dynamic>> apartments = [];
  bool isLoading = true;
  String getTenantName(dynamic tenant) {
    if (tenant is Map && tenant["name"] != null) {
      return tenant["name"];
    }
    return "Available";
  }

  List<String> get tabs {
    final all = apartments.length;

    final booked = apartments.where((f) => f["bookedTenentId"] != null).length;

    final notice = apartments.where((f) => f["noticeTenentId"] != null).length;

    final available =
        apartments
            .where(
              (f) => f["bookedTenentId"] == null && f["noticeTenentId"] == null,
            )
            .length;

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
    _tabController = TabController(length: 4, vsync: this);
    fetchFlats();
  }

  Future<void> fetchFlats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final res = await http.get(
        Uri.parse("${ApiConstants.fetchHouseById}?id=${widget.propertyId}"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
      );

      if (res.statusCode != 200) {
        setState(() => isLoading = false);
        return;
      }
      log("========== HOUSE API RAW RESPONSE ==========");
      log("Status Code: ${res.statusCode}");
      log("Response Body: ${res.body}");
      log("===========================================");

      final body = jsonDecode(res.body);
      final data = body['data'];

      /// 🔥 READ DIRECTLY FROM `flats`
      final List<dynamic> flats = data['flats'] ?? [];
      log("Total flats fetched: ${flats.length}");

      if (flats.isNotEmpty) {
        final firstFlat = flats.first;

        log("---- FIRST FLAT DEBUG ----");
        log("Flat ID: ${firstFlat['_id']}");
        log("bookedTenentId value: ${firstFlat['bookedTenentId']}");
        log("bookedTenentId type: ${firstFlat['bookedTenentId']?.runtimeType}");
        log("noticeTenentId value: ${firstFlat['noticeTenentId']}");
        log("noticeTenentId type: ${firstFlat['noticeTenentId']?.runtimeType}");
        log("--------------------------");
      }

      final List<Map<String, dynamic>> flatList =
          flats.map((f) {
            final Map<String, dynamic>? noticeTenant =
                f["noticeTenentId"] != null
                    ? Map<String, dynamic>.from(f["noticeTenentId"])
                    : null;

            final Map<String, dynamic>? bookedTenant =
                f["bookedTenentId"] != null
                    ? Map<String, dynamic>.from(f["bookedTenentId"])
                    : null;

            final monthlyRent =
                noticeTenant?['monthlyRent'] ??
                bookedTenant?['monthlyRent'] ??
                f['monthlyRent'];

            String derivedStatus;

            if (f['noticeTenentId'] != null) {
              derivedStatus = "Notice";
            } else if (f['bookedTenentId'] != null) {
              derivedStatus = "Booked";
            } else {
              derivedStatus = "Available";
            }

            return {
              "flatId": f['_id'],
              "wing": f['wing'] ?? '',
              "flatNumber": f['flatNumber'].toString(),
              "flatType": f['flatType'] ?? '',
              "status": derivedStatus,

              // ✅ JUST PASS WHAT BACKEND SENT
              "bookedTenentId": bookedTenant,
              "noticeTenentId": noticeTenant,

              "monthlyRent": monthlyRent,

              // House-level info
              "houseName": data['name'],
              "houseAddress1": data['houseAddress1'],
              "houseAddress2": data['houseAddress2'],
              "ownerName": data['ownerName'],
              "mobile": data['mobileNumber'],
              "alternateMobile": data['altMoNo'],
              "email": data['email'],
              "ownerAddress": data['ownerAddress'],
            };
          }).toList();

      setState(() {
        apartments = flatList;
        isLoading = false;
      });
    } catch (e) {
      log("House fetch error: $e");
      setState(() => isLoading = false);
    }
  }

  void debugTenantReuse() {
    final Map<String, List<String>> tenantToFlats = {};

    for (final flat in apartments) {
      for (final key in ["bookedTenentId", "noticeTenentId"]) {
        final tenant = flat[key];
        if (tenant != null) {
          tenantToFlats.putIfAbsent(tenant["_id"], () => []);
          tenantToFlats[tenant["_id"]]!.add(flat["flatNumber"]);
        }
      }
    }

    tenantToFlats.forEach((id, flats) {
      if (flats.length > 1) {
        log("⚠️ Tenant $id linked to multiple flats: $flats");
      }
    });
  }

  void _showTenantOnlyOptions(Map<String, dynamic> flat) {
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
              /// EDIT RENT
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: Colors.green),
                title: const Text("Edit Rent"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditRentDialog(flat);
                },
              ),

              /// EDIT TENANT
              ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                title: const Text("Edit Tenant"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTenantDialog(flat);
                },
              ),

              /// 🔥 UNDO BUTTON (Only if Notice exists)
              if (flat["noticeTenentId"] != null)
                ListTile(
                  leading: const Icon(Icons.undo, color: Colors.red),
                  title: const Text("Undo Notice"),
                  onTap: () async {
                    Navigator.pop(context);

                    final success = await _undoNotice(flat);

                    if (success) {
                      await fetchFlats();
                      _showSuccess(context, "Notice reverted to Booked");
                    } else {
                      _showError(context, "Undo failed");
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _undoNotice(Map<String, dynamic> flat) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "flatId": flat["flatId"],
      "wing": flat["wing"],
      "removeNotice": true, // 🔥 THIS IS IMPORTANT
    };

    final res = await http.put(
      Uri.parse(ApiConstants.editHouseFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    final decoded = jsonDecode(res.body);

    return res.statusCode == 200 && decoded["success"] == true;
  }

  void _showFlatOptions(BuildContext context, Map<String, dynamic> flat) {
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
              // 👁️ VIEW DETAILS
              // 👁️ VIEW DETAILS
              ListTile(
                leading: const Icon(Icons.visibility, color: Colors.teal),
                title: const Text("View Flat Details"),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => HouseFlatDetailsViewScreen(flatData: flat),
                    ),
                  );
                },
              ),

              // ✏️ EDIT FLAT
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text("Edit Flat"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditFlatDialog(flat);
                },
              ),

              // 🗑️ DELETE FLAT
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Delete Flat"),
                onTap: () async {
                  Navigator.pop(context);

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text("Delete Flat"),
                          content: const Text(
                            "Are you sure you want to delete this flat?",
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
                    final success = await deleteFlatBackend(
                      flatId: flat["flatId"],
                    );

                    if (success) {
                      await fetchFlats();
                      _showSuccess(context, "Flat deleted successfully");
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

  void _showEditRentDialog(Map<String, dynamic> flat) async {
    final tenant = flat["noticeTenentId"] ?? flat["bookedTenentId"];

    if (tenant == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No tenant assigned")));
      return;
    }

    final currentRent = flat["monthlyRent"];
    final rentController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Monthly Rent"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Current Rent",
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    currentRent != null ? "₹ $currentRent" : "Not set",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rentController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Update Monthly Rent",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newRent = rentController.text.trim();
                  if (newRent.isEmpty) return;

                  await _updateHouseFlat(flat, {"monthlyRent": newRent});

                  setState(() {
                    flat["monthlyRent"] = newRent;
                  });

                  Navigator.pop(context);
                },
                child: const Text("Update"),
              ),
            ],
          ),
    );
  }

  void _showEditTenantDialog(Map<String, dynamic> flat) async {
    if (flat["bookedTenentId"] == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No tenant assigned")));
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    await _updateHouseFlat(flat, {
      "noticeTenentId": flat["bookedTenentId"]["_id"],
      "leavingDate": picked.toIso8601String().split("T").first,
      "status": "Notice",
    });
  }

  void _showEditFlatDialog(Map<String, dynamic> flat) async {
    final wingController = TextEditingController(text: flat["wing"]);
    final flatController = TextEditingController(
      text: flat["flatNumber"].toString(),
    );

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Edit Flat"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: wingController,
                  decoration: const InputDecoration(labelText: "Wing"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: flatController,
                  decoration: const InputDecoration(labelText: "Flat Number"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "wing": wingController.text.trim(),
                    "flatNumber": flatController.text.trim(),
                  });
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );

    if (result == null) return;

    await editFlatBackend(
      flatId: flat["flatId"],
      wing: result["wing"]!,
      newFlatNumber: result["flatNumber"]!,
    );

    await fetchFlats();
  }

  Future<void> _updateHouseFlat(
    Map<String, dynamic> flat,
    Map<String, dynamic> updates,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final body = {
      "appartmentId": widget.propertyId,
      "flatId": flat["flatId"],
      "wing": flat["wing"],
      ...updates,
    };

    await http.put(
      Uri.parse(ApiConstants.editHouseFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token!,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    await fetchFlats();
  }

  Future<bool> editFlatBackend({
    required String flatId,
    required String wing,
    required String newFlatNumber,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "flatId": flatId,
      "wing": wing,
      "flatNumber": newFlatNumber,
    };

    final res = await http.put(
      Uri.parse(ApiConstants.editHouseFlat), // or correct house edit-flat API
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return res.statusCode == 200 && jsonDecode(res.body)["success"] == true;
  }

  Future<bool> markFlatAsNotice({
    required String flatId,
    required String wing,
    required String tenantId,
    required DateTime leavingDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "flatId": flatId,
      "wing": wing,
      "noticeTenentId": tenantId,
      "leavingDate": leavingDate.toIso8601String().split("T").first,
      "status": "Notice",
    };

    final res = await http.put(
      Uri.parse(ApiConstants.editHouseFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return res.statusCode == 200 && jsonDecode(res.body)["success"] == true;
  }

  Future<bool> deleteFlatBackend({required String flatId}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return false;

    final body = {"appartmentId": widget.propertyId, "flatId": flatId};

    final res = await http.put(
      Uri.parse(ApiConstants.deleteHouseFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return res.statusCode == 200 && jsonDecode(res.body)["success"] == true;
  }

  void _showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget _statusChip(String text, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            /// Bottom background image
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
                /// HEADER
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
                        "${widget.houseName} (${apartments.length})",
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

                /// SEARCH + ADD FLAT
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 45,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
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
                      SizedBox(
                        height: 45,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => AddHouseFlatScreen(
                                      houseId: widget.propertyId,
                                      existingFlats: apartments,
                                    ),
                              ),
                            );

                            if (result != null &&
                                result is Map<String, dynamic>) {
                              final enrichedFlat = {
                                ...result,

                                // 🔥 ADD HOUSE-LEVEL DATA HERE (ONCE)
                                "houseName": widget.houseName,
                                "houseAddress1":
                                    apartments.isNotEmpty
                                        ? apartments.first["houseAddress1"]
                                        : "",
                                "houseAddress2":
                                    apartments.isNotEmpty
                                        ? apartments.first["houseAddress2"]
                                        : "",
                                "ownerName":
                                    apartments.isNotEmpty
                                        ? apartments.first["ownerName"]
                                        : "",
                                "mobile":
                                    apartments.isNotEmpty
                                        ? apartments.first["mobile"]
                                        : "",
                                "alternateMobile":
                                    apartments.isNotEmpty
                                        ? apartments.first["alternateMobile"]
                                        : "",
                                "email":
                                    apartments.isNotEmpty
                                        ? apartments.first["email"]
                                        : "",
                                "ownerAddress":
                                    apartments.isNotEmpty
                                        ? apartments.first["ownerAddress"]
                                        : "",
                              };

                              await fetchFlats();
                            }
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text("Add Flat"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F2A44),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// TABS
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1FB198),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF1FB198),
                  tabs: tabs.map((t) => Tab(text: t)).toList(),
                ),

                const SizedBox(height: 8),

                /// LIST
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

                                  Color statusColor;
                                  switch (flat["status"]) {
                                    case "Notice":
                                      statusColor = Colors.orange;
                                      break;
                                    case "Booked":
                                      statusColor = Colors.grey;
                                      break;
                                    default:
                                      statusColor = Colors.green;
                                  }

                                  return GestureDetector(
                                    onLongPress: () {
                                      _showFlatOptions(context, flat);
                                    },
                                    onTap: () async {
                                      if (flat["bookedTenentId"] != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "This flat is already booked",
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      final enrichedFlat = {
                                        ...flat,
                                        "houseName":
                                            flat["houseName"] ??
                                            widget.houseName,
                                        "houseAddress1":
                                            flat["houseAddress1"] ?? "",
                                        "houseAddress2":
                                            flat["houseAddress2"] ?? "",
                                        "ownerName": flat["ownerName"] ?? "",
                                        "mobile": flat["mobile"] ?? "",
                                        "alternateMobile":
                                            flat["alternateMobile"] ?? "",
                                        "email": flat["email"] ?? "",
                                        "ownerAddress":
                                            flat["ownerAddress"] ?? "",
                                      };

                                      final updatedFlat = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (_) =>
                                                  HouseFlatTenentDetailsScreen(
                                                    flatData: enrichedFlat,
                                                    propertyId:
                                                        widget.propertyId,
                                                  ),
                                        ),
                                      );

                                      if (updatedFlat != null && mounted) {
                                        await fetchFlats();
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Color(0xFFE0E0E0),
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 4,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: statusColor,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              "${flat["wing"]} ${flat["flatNumber"]}",
                                              style: const TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          buildTenantChips(flat),
                                        ],
                                      ),
                                    ),
                                  );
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
