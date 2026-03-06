import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/ApartmentViewscreen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addFlat_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/apartmentFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenant_details_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApartmentFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String propertyName;

  const ApartmentFlatDisplayListScreen({
    super.key,
    required this.propertyId,
    required this.propertyName,
  });

  @override
  State<ApartmentFlatDisplayListScreen> createState() =>
      _ApartmentFlatDisplayListScreenState();
}

class _ApartmentFlatDisplayListScreenState
    extends State<ApartmentFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  List<String> get tabs {
    final all = apartments.length;
    final notice = apartments.where((f) => f["noticeTenentId"] != null).length;
    final booked = apartments.where((f) => f["bookedTenentId"] != null).length;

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

  List<Map<String, dynamic>> apartments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this)..addListener(() {
      setState(() {});
    });

    _loadData();
  }

  Future<void> _loadData() async {
    await fetchFlats();
  }

  Map<String, dynamic>? cloneTenant(dynamic tenant) {
    if (tenant == null) return null;

    return {
      "_id": tenant["_id"],
      "name": tenant["name"],
      "email": tenant["email"],
      "mobile": tenant["mobile"],
      "monthlyRent": tenant["monthlyRent"],
      "leavingDate": tenant["leavingDate"],
    };
  }

  Future<void> fetchFlats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      log("Token used for request: $token");
      log("Fetching flats for property ID: ${widget.propertyId}");

      final url = Uri.parse(
        "${ApiConstants.fetchPropertyById}?id=${widget.propertyId}",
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
      log("Raw response body: ${res.body}");

      if (res.statusCode != 200) {
        log("Request failed with status: ${res.statusCode}");
        setState(() => isLoading = false);
        return;
      }

      final Map<String, dynamic> body = jsonDecode(res.body);

      if (body['success'] != true || body['data'] == null) {
        log("API returned success=false or missing data");
        setState(() => isLoading = false);
        return;
      }

      final List<dynamic> wings =
          body['data']['details'] as List<dynamic>? ?? [];

      final List<Map<String, dynamic>> flatList = [];
      for (final wing in wings) {
        final String wingName = wing['wing']?.toString() ?? '';
        final List<dynamic> flats = wing['flats'] as List<dynamic>? ?? [];

        for (final f in flats) {
          log("FLAT RAW DATA => ${jsonEncode(f)}");

          final Map<String, dynamic>? noticeTenant = cloneTenant(
            f["noticeTenentId"],
          );

          final Map<String, dynamic>? bookedTenant = cloneTenant(
            f["bookedTenentId"],
          );

          final String status = f["status"]?.toString() ?? "";

          flatList.add({
            "wing": wingName,
            "flatNumber": f['flatNumber']?.toString() ?? '',
            "flatType": f['flatType']?.toString() ?? '',
            "status": f['status']?.toString() ?? '',
            "flatId": f['_id']?.toString() ?? '',

            "bookedTenentId": bookedTenant,
            "noticeTenentId": noticeTenant,
            "monthlyRent":
                f["monthlyRent"] ??
                noticeTenant?["monthlyRent"] ??
                bookedTenant?["monthlyRent"],

            "leavingDate": f["leavingDate"],

            "name": body['data']['name'] ?? '',
            "address":
                "${body['data']['propertyAddress1'] ?? ''}, ${body['data']['propertyAddress2'] ?? ''}",
            "propertyName": body['data']['name'] ?? '',
            "propertyAddress1": body['data']['propertyAddress1'] ?? '',
            "propertyAddress2": body['data']['propertyAddress2'] ?? '',
            "ownerName": f['ownerName']?.toString() ?? '',
            "mobile": f['mobileNumber']?.toString() ?? '',
            "alternateMobile": f['altMoNo']?.toString() ?? '',
            "email": f['email']?.toString() ?? '',
            "ownerAddress": f['ownerAddress']?.toString() ?? '',
          });
        }
      }

      setState(() {
        apartments = flatList;
        isLoading = false;
      });

      log("Final parsed flat list: $flatList");
    } catch (e) {
      log("Error fetching flats: $e");
      setState(() => isLoading = false);
    }
  }

  Future<bool> editFlatBackend(
    String flatId,
    String newFlatNumber,
    String wing,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "wing": wing,
      "flatId": flatId,
      "flatNumber": newFlatNumber,
    };

    log("EDIT FLAT REQUEST BODY => $body");

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.editApartmentFlat),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      log("EDIT FLAT STATUS => ${response.statusCode}");
      log("EDIT FLAT BODY => ${response.body}");

      return response.statusCode == 200 &&
          jsonDecode(response.body)["success"] == true;
    } catch (e) {
      log("Edit flat error: $e");
      return false;
    }
  }

  Future<bool> _undoNotice(Map<String, dynamic> flat) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final body = {
      "appartmentId": widget.propertyId,
      "wing": flat["wing"], // ✅ IMPORTANT (required by backend)
      "flatId": flat["flatId"],
      "removeNotice": true,
    };

    final res = await http.put(
      Uri.parse(ApiConstants.editApartmentFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token!,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 && data["success"] == true) {
      await fetchFlats();
      return true;
    }

    return false;
  }

  Future<bool> editWingBackend({
    required String oldWing,
    required String newWing,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "wing": oldWing,
      "newWing": newWing,
    };

    log("EDIT WING REQUEST BODY => $body");

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.editWing),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      log("EDIT WING STATUS => ${response.statusCode}");
      log("EDIT WING BODY => ${response.body}");

      return response.statusCode == 200 &&
          jsonDecode(response.body)["success"] == true;
    } catch (e) {
      log("Edit wing error: $e");
      return false;
    }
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
      "wing": wing,
      "flatId": flatId,
      "noticeTenentId": tenantId,
      "leavingDate": leavingDate.toIso8601String().split("T").first,
    };

    log("NOTICE REQUEST => $body");

    final res = await http.put(
      Uri.parse(ApiConstants.editApartmentFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return res.statusCode == 200 && jsonDecode(res.body)["success"] == true;
  }

  Future<bool> deleteFlatBackend(String flatId, String wing) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    final body = {
      "appartmentId": widget.propertyId,
      "wing": wing,
      "flatId": flatId,
    };

    log("DELETE FLAT REQUEST BODY => $body");

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.deleteApartmentFlat),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      log("DELETE FLAT STATUS => ${response.statusCode}");
      log("DELETE FLAT BODY => ${response.body}");

      return response.statusCode == 200 &&
          jsonDecode(response.body)["success"] == true;
    } catch (e) {
      log("Delete flat error: $e");
      return false;
    }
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
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: Colors.green),
                title: const Text("Edit Rent"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditRentDialog(flat);
                },
              ),

              ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                title: const Text("Edit Tenant"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTenantDialog(flat);
                },
              ),

              ListTile(
                leading: const Icon(Icons.home_work, color: Colors.blue),
                title: const Text("Edit Flat"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditFlatDialog(flat);
                },
              ),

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
                      flat["flatId"],
                      flat["wing"],
                    );

                    if (success) {
                      await fetchFlats();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Flat deleted successfully"),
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

  void _showTenantOnlyOptions(BuildContext context, Map<String, dynamic> flat) {
    final bool isSingleNoticeTenant =
        flat["noticeTenentId"] != null && flat["bookedTenentId"] == null;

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
                leading: const Icon(Icons.currency_rupee, color: Colors.green),
                title: const Text("Edit Rent"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditRentDialog(flat);
                },
              ),

              ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                title: const Text("Edit Tenant"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTenantDialog(flat);
                },
              ),

              // 🔴 UNDO NOTICE OPTION
              ListTile(
                leading: const Icon(Icons.undo, color: Colors.red),
                title: const Text("Undo Tenant Notice Period"),
                enabled: isSingleNoticeTenant,
                onTap:
                    isSingleNoticeTenant
                        ? () async {
                          Navigator.pop(context); // Close bottom sheet

                          final confirm = await showDialog<bool>(
                            context: context,
                            builder:
                                (_) => AlertDialog(
                                  title: const Text("Undo Notice"),
                                  content: const Text(
                                    "Are you sure you want to revert this tenant back to Booked?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed:
                                          () => Navigator.pop(context, false),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      onPressed:
                                          () => Navigator.pop(context, true),
                                      child: const Text("Undo"),
                                    ),
                                  ],
                                ),
                          );

                          if (confirm != true) return;

                          final success = await _undoNotice(flat);

                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Notice reverted to Booked"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Undo failed"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                        : null,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFlatOnlyOptions(BuildContext context, Map<String, dynamic> flat) {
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
              ListTile(
                leading: const Icon(Icons.visibility, color: Colors.teal),
                title: const Text("View Flat Details"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => ApartmentFlatDetailsViewScreen(flatData: flat),
                    ),
                  );
                },
              ),

              // ✏️ EDIT FLAT
              ListTile(
                leading: const Icon(Icons.home_work, color: Colors.blue),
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
                      flat["flatId"],
                      flat["wing"],
                    );

                    if (success) {
                      await fetchFlats();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Flat deleted successfully"),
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

  void _showTenantOptions(BuildContext context, Map<String, dynamic> flat) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                _showEditRentDialog(flat);
              },
              child: const Text(
                "Edit Rent",
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                _showEditTenantDialog(flat);
              },
              child: const Text(
                "Edit Tenant",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.black87,
      ),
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

    // 🔹 FETCH TENANT (SOURCE OF TRUTH)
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
                // 🔹 CURRENT RENT (NON-EDITABLE)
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

                // 🔹 UPDATE RENT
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

                  // 🔹 UPDATE RENT (TENANT ONLY)
                  await _updateFlat(flat, {"monthlyRent": newRent});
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

    // 🔒 DO NOT override notice tenant if already exists
    if (flat["noticeTenentId"] != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Flat already in notice")));
      return;
    }

    await _updateFlat(flat, {
      "noticeTenentId": flat["bookedTenentId"]["_id"],
      "leavingDate": picked.toIso8601String().split("T").first,
    });
  }

  void _showEditFlatDialog(Map<String, dynamic> flat) async {
    final wingController = TextEditingController(text: flat["wing"]);
    final flatController = TextEditingController(text: flat["flatNumber"]);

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

    if (result["wing"] != flat["wing"]) {
      await editWingBackend(oldWing: flat["wing"], newWing: result["wing"]!);
    }

    if (result["flatNumber"] != flat["flatNumber"]) {
      await editFlatBackend(
        flat["flatId"],
        result["flatNumber"]!,
        result["wing"]!,
      );
    }

    await fetchFlats();
  }

  Future<Map<String, dynamic>?> fetchTenantById(String tenantId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final res = await http.post(
      Uri.parse("${ApiConstants.fetchTenentProfile}?id=$tenantId"),
      headers: {
        "Content-Type": "application/json",
        "x-access-token": token ?? "",
      },
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 && data["success"] == true) {
      return data["data"];
    }
    return null;
  }

  Future<void> _deleteFlat(Map<String, dynamic> flat) async {
    final success = await deleteFlatBackend(flat["flatId"], flat["wing"]);

    if (success) {
      await fetchFlats();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Flat deleted successfully")),
      );
    }
  }

  Future<void> _updateFlat(
    Map<String, dynamic> flat,
    Map<String, dynamic> updates,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final Map<String, dynamic> safeUpdates = Map<String, dynamic>.from(updates);

    // 🔒 PRESERVE NOTICE TENANT IF EXISTS
    if (updates.containsKey("bookedTenentId") &&
        flat["noticeTenentId"] != null &&
        !updates.containsKey("noticeTenentId")) {
      safeUpdates["noticeTenentId"] = flat["noticeTenentId"]["_id"];
    }

    final body = {
      "appartmentId": widget.propertyId,
      "wing": flat["wing"],
      "flatId": flat["flatId"],
      ...safeUpdates,
    };

    log("SAFE UPDATE BODY => ${jsonEncode(body)}");

    await http.put(
      Uri.parse(ApiConstants.editApartmentFlat),
      headers: {
        "Authorization": "Bearer $token",
        "x-access-token": token!,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    await fetchFlats();
  }

  Widget _statusBar(Color color) {
    return Container(
      width: 4,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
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
          name: tenant["name"] ?? "Booked",
          color: Colors.grey,
          tenantId: tenant["_id"],
          flat: flat,
        ),
      );
    }

    if (chips.isEmpty) {
      chips.add(_tenantChip("Available", Colors.green));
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
                (_) => TenantDetailsScreen(
                  tenantId: tenantId,
                  propertyId: widget.propertyId,
                  flatId: flat["flatId"],
                ),
          ),
        );
      },
      onLongPress: () {
        _showTenantOnlyOptions(context, flat);
      },
      child: _tenantChip(name, color),
    );
  }

  List<Map<String, dynamic>> get filteredApartments {
    List<Map<String, dynamic>> baseList;

    switch (_tabController.index) {
      case 1: // Booked
        baseList =
            apartments
                .where(
                  (f) =>
                      f["bookedTenentId"] != null &&
                      f["noticeTenentId"] == null,
                )
                .toList();
        break;

      case 2: // Available
        baseList =
            apartments
                .where(
                  (f) =>
                      f["bookedTenentId"] == null &&
                      f["noticeTenentId"] == null,
                )
                .toList();
        break;

      case 3: // Notice
        baseList =
            apartments.where((f) => f["noticeTenentId"] != null).toList();
        break;

      default:
        baseList = apartments;
    }

    // 🔍 APPLY SEARCH FILTER
    if (_searchQuery.isEmpty) return baseList;

    return baseList.where((flat) {
      final wing = flat["wing"]?.toString().toLowerCase() ?? "";
      final flatNumber = flat["flatNumber"]?.toString().toLowerCase() ?? "";

      final combined = "$wing$flatNumber".replaceAll(" ", "");

      final search = _searchQuery.replaceAll(" ", "");

      return combined.contains(search);
    }).toList();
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
                              "${widget.propertyName} (${apartments.length})",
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => AppartmentAddFlatScreen(
                                    propertyId: widget.propertyId,
                                    propertyName: widget.propertyName,
                                    existingFlats: apartments,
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
                  unselectedLabelColor: Color.fromRGBO(133, 133, 133, 1),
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
                              final list =
                                  filteredApartments; // ✅ CORRECT PLACE

                              return ListView.separated(
                                itemCount: list.length,
                                separatorBuilder:
                                    (context, index) => const Divider(
                                      color: Colors.grey,
                                      thickness: 1,
                                      height: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final flat =
                                      list[index]; // ✅ USE FILTERED LIST

                                  final String wing = flat["wing"] ?? "";
                                  final String flatNumber =
                                      flat["flatNumber"] ?? "";

                                  Color statusColor;
                                  if (flat["noticeTenentId"] != null) {
                                    statusColor = Colors.orange;
                                  } else if (flat["bookedTenentId"] != null) {
                                    statusColor = Colors.grey;
                                  } else {
                                    statusColor = Colors.green;
                                  }

                                  return GestureDetector(
                                    onLongPress: () {
                                      _showFlatOnlyOptions(context, flat);
                                    },

                                    child: ListTile(
                                      leading: _statusBar(statusColor),
                                      title: InkWell(
                                        onTap: () async {
                                          // ❌ BLOCK IF BOOKED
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

                                          final updatedFlat = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) =>
                                                      ApartmentFlatTenentDetailsScreen(
                                                        propertyId:
                                                            widget.propertyId,
                                                        flatData: Map<
                                                          String,
                                                          dynamic
                                                        >.from(flat), // ✅ COPY
                                                      ),
                                            ),
                                          );

                                          if (updatedFlat != null && mounted) {
                                            await fetchFlats(); // ✅ refresh list
                                          }
                                        },
                                        child: Text(
                                          " $wing  $flatNumber",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),

                                      trailing: buildTenantChips(flat),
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
