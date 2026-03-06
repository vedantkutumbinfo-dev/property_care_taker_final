import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/PGTenantDetailsScreen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PgTenantDetails.dart';
import 'package:property_care_taker/Dashboard/PGScreens/ViewBedDetailsScreen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/pgFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PGRoomDetailsScreen extends StatefulWidget {
  final String pgId;
  final String pgName;

  final String flatId;
  final int flatNumber;

  final String roomId;
  final int roomNumber;

  final Map<String, dynamic> flatData; // ✅ FULL FLAT + PG DATA

  const PGRoomDetailsScreen({
    super.key,
    required this.pgId,
    required this.pgName,
    required this.flatId,
    required this.flatNumber,
    required this.roomId,
    required this.roomNumber,

    required this.flatData, // ✅ ADD THIS
  });

  @override
  State<PGRoomDetailsScreen> createState() => _PGRoomDetailsScreenState();
}

class _PGRoomDetailsScreenState extends State<PGRoomDetailsScreen> {
  List<dynamic> beds = [];
  bool isLoading = true;
  Map<String, Map<String, dynamic>> tenantNameMap = {};

  void _showBedOptions(Map<String, dynamic> bed) {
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
              // 1️⃣ EDIT RENT
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: Colors.green),
                title: const Text("Edit Rent"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditRentDialog(bed);
                },
              ),

              // 2️⃣ EDIT TENANT
              ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                title: const Text("Edit Tenant"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTenantDialog(bed);
                },
              ),

              // 3️⃣ EDIT BED
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text("Edit Bed"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditBedDialog(bed); // already exists
                },
              ),

              // 4️⃣ DELETE BED
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Delete Bed"),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteBed(bed); // already exists
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditRentDialog(Map<String, dynamic> bed) async {
    final tenant = bed["noticeTenentId"] ?? bed["bookedTenentId"];

    if (tenant == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No tenant assigned")));
      return;
    }

    // ✅ SAME SOURCE OF TRUTH AS HOUSE & APARTMENT
    final currentRent =
        bed["monthlyRent"] ??
        (bed["noticeTenentId"]?["monthlyRent"]) ??
        (bed["bookedTenentId"]?["monthlyRent"]);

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
                // 🔹 CURRENT RENT (READ ONLY)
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

                  final prefs = await SharedPreferences.getInstance();
                  final token = prefs.getString("token") ?? "";

                  await http.put(
                    Uri.parse(ApiConstants.editPgBed),
                    headers: {
                      "Content-Type": "application/json",
                      "Authorization": "Bearer $token",
                      "x-access-token": token,
                    },
                    body: jsonEncode({
                      "pgId": widget.pgId,
                      "flatId": widget.flatId,
                      "roomId": widget.roomId,
                      "bedId": bed["_id"],
                      "monthlyRent": newRent,
                    }),
                  );

                  Navigator.pop(context);
                  await fetchBeds(); // ✅ refresh UI
                },
                child: const Text("Update"),
              ),
            ],
          ),
    );
  }

  void _showEditTenantDialog(Map<String, dynamic> bed) async {
    if (bed["bookedTenentId"] == null) {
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

    await _markTenantAsNotice(bed, picked);
  }

  void _confirmDeleteBed(Map<String, dynamic> bed) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Delete Bed"),
            content: Text(
              "Are you sure you want to delete Bed ${bed["bedNumber"]}?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context);
                  _deleteBed(bed);
                },
                child: const Text("Delete"),
              ),
            ],
          ),
    );
  }

  void _showBedOnlyOptions(Map<String, dynamic> bed) {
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
                leading: const Icon(Icons.visibility, color: Colors.teal),
                title: const Text("View Bed Details"),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => ViewBedDetailsScreen(
                            flatData: widget.flatData,
                            bedData: bed,
                            flatId: widget.flatId,
                            pgId: widget.pgId,
                            roomId: widget.roomId,
                          ),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text("Edit Bed"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditBedDialog(bed);
                },
              ),

              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Delete Bed"),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteBed(bed);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTenantOnlyOptions(Map<String, dynamic> bed) {
    final bool isNoticeOnly =
        bed["noticeTenentId"] != null && bed["bookedTenentId"] == null;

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
              // 1️⃣ EDIT RENT
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: Colors.green),
                title: const Text("Edit Rent"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditRentDialog(bed);
                },
              ),

              // 2️⃣ EDIT TENANT
              ListTile(
                leading: const Icon(Icons.person, color: Colors.orange),
                title: const Text("Edit Tenant"),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTenantDialog(bed);
                },
              ),

              // 3️⃣ 🔥 UNDO NOTICE
              ListTile(
                leading: const Icon(Icons.undo, color: Colors.red),
                title: const Text("Undo Tenant Notice Period"),
                enabled: isNoticeOnly,
                onTap:
                    isNoticeOnly
                        ? () async {
                          Navigator.pop(context);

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

                          final success = await _undoNotice(bed);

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

  void _showEditBedDialog(Map<String, dynamic> bed) async {
    if (bed["bookedTenentId"] == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No tenant to mark notice")));
      return;
    }

    DateTime? selectedDate;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Update Leaving Date"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selectedDate == null
                      ? "No date selected"
                      : "Leaving: ${selectedDate!.toLocal().toString().split(' ')[0]}",
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      selectedDate = picked;
                      (context as Element).markNeedsBuild();
                    }
                  },
                  child: const Text("Select Leaving Date"),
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
                  if (selectedDate == null) return;

                  Navigator.pop(context);
                  _markTenantAsNotice(bed, selectedDate!);
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  Future<void> _markTenantAsNotice(
    Map<String, dynamic> bed,
    DateTime leavingDate,
  ) async {
    final booked = bed["bookedTenentId"];
    if (booked == null) return;

    final tenantId =
        booked is Map ? booked["_id"].toString() : booked.toString();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final res = await http.put(
      Uri.parse(ApiConstants.editPgBed), // ✅ NEW API
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
        "x-access-token": token,
      },
      body: jsonEncode({
        "pgId": widget.pgId,
        "flatId": widget.flatId,
        "roomId": widget.roomId,
        "bedId": bed["_id"],

        "noticeTenentId": tenantId, // 🔥 booked → notice
        "leavingDate": leavingDate.toIso8601String(),
      }),
    );

    debugPrint("EDIT PG BED → ${res.statusCode}");

    if (res.statusCode == 200) {
      await fetchBeds(); // refresh UI
    }
  }

  Future<void> _deleteBed(Map<String, dynamic> bed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final res = await http.put(
        Uri.parse(ApiConstants.addRemoveBed),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode({
          "pgId": widget.pgId,
          "flatId": widget.flatId,
          "roomId": widget.roomId,
          "bedId": bed["_id"],
          "isRemove": true,
        }),
      );

      if (res.statusCode == 200) {
        debugPrint("✅ Bed deleted successfully");
        await fetchBeds(); // 🔥 refresh UI
      } else {
        debugPrint("❌ Delete failed: ${res.body}");
      }
    } catch (e) {
      debugPrint("❌ Error deleting bed: $e");
    }
  }

  Future<bool> _undoNotice(Map<String, dynamic> bed) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final res = await http.put(
      Uri.parse(ApiConstants.editPgBed),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
        "x-access-token": token,
      },
      body: jsonEncode({
        "pgId": widget.pgId,
        "flatId": widget.flatId,
        "roomId": widget.roomId,
        "bedId": bed["_id"],
        "removeNotice": true,
      }),
    );

    if (res.statusCode == 200) {
      await fetchBeds(); // refresh UI
      return true;
    }

    return false;
  }

  @override
  void initState() {
    super.initState();

    fetchBeds(); // 🔥 ALWAYS FETCH FRESH DATA
  }

  Future<void> fetchBeds() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final res = await http.get(
      Uri.parse("${ApiConstants.fetchPg}?id=${widget.pgId}"),
      headers: {"Content-Type": "application/json", "x-access-token": token},
    );

    if (res.statusCode != 200) {
      debugPrint("❌ Failed to fetch PG");
      return;
    }

    final data = jsonDecode(res.body)["data"];

    final flat = (data["flats"] as List).firstWhere(
      (f) => f["_id"] == widget.flatId,
    );

    final room = (flat["rooms"] as List).firstWhere(
      (r) => r["_id"] == widget.roomId,
    );

    setState(() {
      beds = room["beds"];
      tenantNameMap.clear();
      isLoading = false;
    });

    debugPrint("🛏️ BEDS RAW DATA →");
    for (final bed in beds) {
      debugPrint(
        "Bed ${bed["bedNumber"]} | "
        "bookedTenentId=${bed["bookedTenentId"]} | "
        "noticeTenentId=${bed["noticeTenentId"]} | "
        "status=${bed["status"]}",
      );
    }

    await fetchTenantNames();
    // ✅ ADD THIS LINE
  }

  Future<void> fetchTenantNames() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final Set<String> tenantIds = {};

    for (final bed in beds) {
      final booked = bed["bookedTenentId"];
      final notice = bed["noticeTenentId"];

      if (booked != null) {
        if (booked is Map && booked["_id"] != null) {
          tenantIds.add(booked["_id"].toString());
        } else if (booked is String) {
          tenantIds.add(booked);
        }
      }

      if (notice != null) {
        if (notice is Map && notice["_id"] != null) {
          tenantIds.add(notice["_id"].toString());
        } else if (notice is String) {
          tenantIds.add(notice);
        }
      }
    }

    // 2️⃣ Fetch tenant names
    for (final tenantId in tenantIds) {
      if (tenantId.toString().isEmpty) continue;
      if (tenantNameMap.containsKey(tenantId)) continue;

      final res = await http.post(
        Uri.parse(
          "${ApiConstants.fetchBrokerTenantProperty}?tenentId=$tenantId",
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        debugPrint("🟡 TENANT API RESPONSE → $body");

        final tenant = body["data"]?["tenant"];

        if (tenant != null && tenant["name"] != null) {
          final key = tenantId.toString();
          tenantNameMap[key] = {
            "name": tenant["name"],
            "leavingDate": tenant["leavingDate"],
          };

          debugPrint(
            "✅ TENANT NAME STORED → ID: $tenantId | NAME: ${tenant["name"]}",
          );
        }
      }
    }
    debugPrint("Tenant Map → $tenantNameMap");

    setState(() {});
  }

  Future<void> _addNewBed() async {
    final TextEditingController bedController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Add New Bed"),
            content: TextField(
              controller: bedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: "Enter Bed Number"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (bedController.text.trim().isEmpty) return;

                  final int bedNumber = int.parse(bedController.text);
                  final alreadyExists = beds.any(
                    (b) => b["bedNumber"] == bedNumber,
                  );

                  if (alreadyExists) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Bed $bedNumber already exists"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // DO NOT TOUCH BELOW THIS
                  Navigator.pop(context);

                  Navigator.pop(context);

                  try {
                    final prefs = await SharedPreferences.getInstance();
                    final token = prefs.getString('token') ?? '';

                    final res = await http.put(
                      Uri.parse(ApiConstants.addRemoveBed),
                      headers: {
                        "Content-Type": "application/json",
                        "Authorization": "Bearer $token",
                        "x-access-token": token,
                      },
                      body: jsonEncode({
                        "pgId": widget.pgId,
                        "flatId": widget.flatId,
                        "roomId": widget.roomId,
                        "isRemove": false,
                        "bedNumber": bedNumber,
                        "status": "Available",
                      }),
                    );

                    if (res.statusCode == 200) {
                      await fetchBeds(); // ✅ ALWAYS refetch
                    } else {
                      debugPrint("Add bed failed: ${res.body}");
                    }
                  } catch (e) {
                    debugPrint("Error adding bed: $e");
                  }
                },
                child: const Text("Add"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  Text(
                    "PG | Flat ${widget.flatNumber} | Room ${widget.roomNumber}",
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // CENTERED ROOM NUMBER
                  Text(
                    "R${widget.roomNumber}",
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  // RIGHT ALIGNED BUTTON
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _addNewBed,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text(
                        "Bed",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF27374D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Stack(
              alignment: Alignment.center,
              children: [
                const Divider(thickness: 1.5),
                Container(
                  width: 215,
                  height: 2,
                  color: const Color(0xFF1FB198),
                ),
              ],
            ),

            Expanded(
              child:
                  beds.isEmpty
                      ? const Center(child: Text("No beds found"))
                      : ListView.builder(
                        itemCount: beds.length,
                        itemBuilder: (_, index) {
                          final bed = beds[index];
                          final bookedId =
                              bed["bookedTenentId"] is Map
                                  ? bed["bookedTenentId"]["_id"]?.toString()
                                  : bed["bookedTenentId"]?.toString();

                          final noticeId =
                              bed["noticeTenentId"] is Map
                                  ? bed["noticeTenentId"]["_id"]?.toString()
                                  : bed["noticeTenentId"]?.toString();

                          debugPrint(
                            "BookedId: $bookedId | Map keys: ${tenantNameMap.keys}",
                          );

                          Color getBedColor(Map<String, dynamic> bed) {
                            if (bed["bookedTenentId"] != null &&
                                bed["noticeTenentId"] != null) {
                              return Colors.orange;
                            }
                            if (bed["bookedTenentId"] != null) {
                              return Colors.grey;
                            }
                            return Colors.green;
                          }

                          debugPrint(
                            "🧩 UI CHECK → "
                            "Bed ${bed["bedNumber"]} | "
                            "bookedId=$bookedId | "
                            "noticeId=$noticeId | "
                            "tenantMapKeys=${tenantNameMap.keys}",
                          );

                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),

                            child: InkWell(
                              onTap: () {
                                // ❌ BLOCK IF BOOKED (even if notice exists)
                                if (bed["bookedTenentId"] != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "This bed is already booked",
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                  return;
                                }

                                // ✅ ALLOW ONLY AVAILABLE or NOTICE-ONLY
                                final enrichedFlatData = {
                                  ...widget.flatData,
                                  "pgId": widget.pgId,
                                  "flatId": widget.flatId,
                                  "roomId": widget.roomId,
                                  "bedId": bed["_id"],
                                  "roomNumber": "R${widget.roomNumber}",
                                  "bedNumber": "B${bed["bedNumber"]}",
                                  "bedStatus": bed["status"],
                                };

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => PGFlatTenentDetailsScreen(

                                          propertyId: widget.pgId,
                                          pgName: widget.pgName,
                                          flatId: widget.flatId,
                                          flatNumber:
                                              widget.flatNumber.toString(),
                                          flatData: enrichedFlatData,
                                        ),
                                  ),
                                );
                              },

                              onLongPress: () {
                                _showBedOnlyOptions(bed);
                              },

                              child: SizedBox(
                                height: 56,
                                child: Row(
                                  children: [
                                    // STATUS BAR
                                    Container(
                                      width: 5,
                                      height: double.infinity,
                                      color: getBedColor(bed),
                                    ),

                                    const SizedBox(width: 12),

                                    // BED TEXT
                                    Expanded(
                                      child: Text(
                                        "Bed ${bed["bedNumber"]}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),

                                    Row(
                                      children: [
                                        // 🟠 OLD TENANT (NOTICE)
                                        if (noticeId != null &&
                                            tenantNameMap.containsKey(noticeId))
                                          _tenantChipClickable(
                                            tenantNameMap[noticeId]?["name"] ??
                                                "",
                                            Colors.orange,
                                            noticeId,
                                            bed,
                                          ),

                                        // ⚪ NEW TENANT (BOOKED)
                                        if (bookedId != null &&
                                            tenantNameMap.containsKey(bookedId))
                                          _tenantChipClickable(
                                            tenantNameMap[bookedId]?["name"] ??
                                                "",
                                            Colors.grey,
                                            bookedId,
                                            bed,
                                          ),

                                        if (bookedId == null &&
                                            noticeId == null)
                                          _tenantChip(
                                            "Available",
                                            Colors.green,
                                          ),
                                      ],
                                    ),

                                    const SizedBox(width: 12),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
            ),

            Image.asset(
              'assets/images/addProperty.png',
              height: 262,
              width: 470,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tenantChip(String name, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        name,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _tenantChipClickable(
    String name,
    Color color,
    String tenantId,
    Map<String, dynamic> bed,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => PGTenantProfileScreen(
      tenantId: tenantId,
      pgId: widget.pgId,
      flatData: widget.flatData,
      roomId: widget.roomId,
      roomNumber: widget.roomNumber,
      bedData: bed,
    ),
  ),
);
      },
      onLongPress: () {
        _showTenantOnlyOptions(bed);
      },
      child: _tenantChip(name, color),
    );
  }
}
