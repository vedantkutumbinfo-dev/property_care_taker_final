import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PgTenantDetails.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:property_care_taker/Utils/api_constants.dart';

class AddTenantOtherDetailsPGScreen extends StatefulWidget {
  final String tenantId;
  final String tenantName;
  final String pgId;
  final Map<String, dynamic> flatData; // ✅ ADD THIS

  const AddTenantOtherDetailsPGScreen({
    super.key,
    required this.tenantId,
    required this.tenantName,
    required this.pgId,
    required this.flatData,
  });

  @override
  State<AddTenantOtherDetailsPGScreen> createState() =>
      _AddTenantOtherDetailsPGScreenState();
}

class _AddTenantOtherDetailsPGScreenState
    extends State<AddTenantOtherDetailsPGScreen>
    with SingleTickerProviderStateMixin {
      
  bool isSaving = false;
  DateTimeRange? _rentDateRange;
  late TabController _tabController;

  // Controllers
  final TextEditingController monthlyRent = TextEditingController();
  final TextEditingController joiningDate = TextEditingController();

  final TextEditingController rentPaymentDate = TextEditingController();
  final TextEditingController securityDeposit = TextEditingController();
  final TextEditingController aadharNumber = TextEditingController();

  final TextEditingController identityCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController agreementCtrl = TextEditingController();
  final TextEditingController imageCtrl = TextEditingController();

  String? identityPath;
  String? addressPath;
  String? agreementPath;
  String? imagePath;
 bool _validateOtherDetails() {
  if (monthlyRent.text.trim().isEmpty ||
      joiningDate.text.trim().isEmpty ||
      _rentDateRange == null ||   // 🔥 important
      securityDeposit.text.trim().isEmpty ||
      aadharNumber.text.trim().isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please fill all the details completely"),
        backgroundColor: Colors.red,
      ),
    );

    return false;
  }

  return true;
}
  
  
  @override
  void initState() {
    super.initState();
    assert(widget.pgId.isNotEmpty, "❌ pgId is empty");
    assert(widget.flatData["bedId"] != null, "❌ bedId missing");
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);
  }

  // -------------------- Helpers --------------------
  InputDecoration _dec(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13),
      suffixIcon: suffix,
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF1FB198)),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
      ),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }
 Future<void> _pickRentDateRangeSimple() async {
  // Pick Start Date
  final DateTime? start = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );

  if (start == null) return;

  // Pick End Date
  final DateTime? end = await showDatePicker(
    context: context,
    initialDate: start,
    firstDate: start,
    lastDate: DateTime(2100),
  );

  if (end == null) return;

  setState(() {
    _rentDateRange = DateTimeRange(start: start, end: end);
    rentPaymentDate.text =
        "${start.day}/${start.month}/${start.year} - "
        "${end.day}/${end.month}/${end.year}";
  });
}

  String _toIsoSafe(String date) {
    try {
      if (date.trim().isEmpty) return "";

      final parts = date.trim().split('/');
      if (parts.length != 3) return "";

      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      return DateTime(year, month, day).toIso8601String().split('T').first;
    } catch (e) {
      log("❌ Date parse failed for value: $date");
      return "";
    }
  }

  Future<void> _pickFile(
    TextEditingController controller,
    void Function(String) onPicked,
  ) async {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text("Camera"),
                  onTap: () async {
                    Navigator.pop(context);
                    final img = await ImagePicker().pickImage(
                      source: ImageSource.camera,
                    );
                    if (img != null) {
                      controller.text = img.path;
                      onPicked(img.path);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.attach_file),
                  title: const Text("Gallery / Files"),
                  onTap: () async {
                    Navigator.pop(context);
                    final result = await FilePicker.platform.pickFiles();
                    if (result != null) {
                      controller.text = result.files.single.path!;
                      onPicked(result.files.single.path!);
                    }
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<String> _encodeFile(String? path) async {
    try {
      if (path == null || path.isEmpty) return "";
      final file = File(path);
      if (!await file.exists()) return "";
      final bytes = await file.readAsBytes();
      return "data:image/jpeg;base64,${base64Encode(bytes)}";
    } catch (e) {
      log("Encode error: $e");
      return "";
    }
  }

  Future<void> updateBedStatus({
    required String pgId,
    required String flatId,
    required String roomId,
    required String bedId,
    required String tenantId,
  }) async {
    log(
      "📤 ASSIGN BED PAYLOAD → ${jsonEncode({"pgId": pgId, "flatId": flatId, "roomId": roomId, "bedId": bedId, "newTenentId": tenantId})}",
    );

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final res = await http.put(
      Uri.parse(ApiConstants.updateTenantOrStatus),
      headers: {"Content-Type": "application/json", "x-access-token": token},
      body: jsonEncode({
        "pgId": pgId,
        "flatId": flatId,
        "roomId": roomId,
        "bedId": bedId,
        "newTenentId": tenantId,
      }),
    );

    log("UPDATE BED STATUS → ${res.statusCode}");
    log("RESPONSE → ${res.body}");

    if (res.statusCode != 200) {
      throw Exception("Failed to assign tenant to bed");
    }
  }

  Future<void> _savePgTenantDocuments() async {
     if (!_validateOtherDetails()) return; 
    if (isSaving) return;
    setState(() => isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Session expired. Please login again.")),
        );
        return;
      }

      // ✅ Validate files
      /* if (identityPath == null ||
          addressPath == null ||
          agreementPath == null ||
          imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload all required documents")),
        );
        return;
      }*/

      // ✅ Validate bed data
      if (!widget.flatData.containsKey("flatId") ||
          !widget.flatData.containsKey("roomId") ||
          !widget.flatData.containsKey("bedId") ||
          widget.flatData["bedId"] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bed assignment data missing")),
        );
        return;
      }
      log("🧪 tenantId = ${widget.tenantId}");
      log("🧪 pgId = ${widget.pgId}");
      log("🧪 flatData = ${widget.flatData}");
      log(
        "🛏️ BED STATE → "
        "bedId=${widget.flatData["bedId"]} | "
        "booked=${widget.flatData["bookedTenentId"]} | "
        "notice=${widget.flatData["noticeTenentId"]}",
      );

      final payload = {
        "id": widget.tenantId,
        "pgId": widget.pgId,
        "monthlyRent": monthlyRent.text,
        "securityDeposite": securityDeposit.text,
        "joiningDate": _toIsoSafe(joiningDate.text),
   "startRentPayDate": _rentDateRange != null
    ? _rentDateRange!.start.toIso8601String().split('T').first
    : "",

"endRentPayDate": _rentDateRange != null
    ? _rentDateRange!.end.toIso8601String().split('T').first
    : "",
        "aadhaarNumber": aadharNumber.text,
        "identityProof": await _encodeFile(identityPath),
        "addressProof": await _encodeFile(addressPath),
        "rentAgreement": await _encodeFile(agreementPath),
        "profileImage": await _encodeFile(imagePath),
      };

      log("📤 PG TENANT DOC PAYLOAD → ${jsonEncode(payload)}");

      // ✅ JSON POST (NOT MULTIPART)
      final res = await http.post(
        Uri.parse(ApiConstants.tenantDocs),
        headers: {"Content-Type": "application/json", "x-access-token": token},
        body: jsonEncode(payload),
      );

      log("📥 DOC STATUS → ${res.statusCode}");
      log("📥 DOC RESPONSE → ${res.body}");

      if (res.statusCode != 200 && res.statusCode != 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Upload failed: ${res.body}")));
        return;
      }

      final hasBookedTenant = widget.flatData["bookedTenentId"] != null;

      final hasNoticeTenant = widget.flatData["noticeTenentId"] != null;

      log(
        "🛏️ BED CHECK → "
        "booked=$hasBookedTenant | notice=$hasNoticeTenant",
      );

      if (!hasBookedTenant) {
        await updateBedStatus(
          pgId: widget.pgId,
          flatId: widget.flatData["flatId"],
          roomId: widget.flatData["roomId"],
          bedId: widget.flatData["bedId"],
          tenantId: widget.tenantId,
        );
      } else {
        log("ℹ️ Bed already has booked tenant, skipping assignment");
      }

      // ✅ SUCCESS
      _showSuccessDialog();
    } catch (e, st) {
      log("❌ SAVE ERROR: $e", stackTrace: st);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong. Try again.")),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // -------------------- UI --------------------
  Widget twoFieldRow(BuildContext context, Widget left, Widget right) {
    return LayoutBuilder(
      builder: (_, c) {
        final w = (c.maxWidth - 16) / 2;
        return Row(
          children: [
            SizedBox(width: w, child: left),
            const SizedBox(width: 16),
            SizedBox(width: w, child: right),
          ],
        );
      },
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
              color: const Color(0xFF1FB198),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.tenantName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // TABS
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1FB198),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1FB198),
              tabs: const [
                Tab(text: "Flat Details"),
                Tab(text: "Tenant Details"),
                Tab(text: "Documents"),
              ],
            ),

            // BODY
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  const Center(child: Text("Flat Details")),
                  const Center(child: Text("Tenant Details")),

                  // DOCUMENTS TAB
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "OTHER DETAILS",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextField(
                          controller: monthlyRent,
                          decoration: _dec("Monthly Rent (Amount in rupees)"),
                        ),

                        const SizedBox(height: 16),
                        TextField(
                          controller: joiningDate,
                          readOnly: true,
                          onTap: () => _pickDate(joiningDate),
                          decoration: _dec(
                            "Joining date",
                            suffix: const Icon(Icons.calendar_month),
                          ),
                        ),

                        const SizedBox(height: 16),
                        twoFieldRow(
                          context,
                         TextField(
  controller: rentPaymentDate,
  readOnly: true,
  onTap: _pickRentDateRangeSimple,
  decoration: _dec(
    "Rent Payment Date Range",
    suffix: const Icon(Icons.calendar_month),
  ),
),
                          TextField(
                            controller: securityDeposit,
                            decoration: _dec("Security Deposit"),
                          ),
                        ),

                        const SizedBox(height: 24),
                        const Text(
                          "DOCUMENT DETAILS",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextField(
                          controller: aadharNumber,
                          decoration: _dec("Aadhar Number"),
                        ),

                        const SizedBox(height: 16),
                        twoFieldRow(
                          context,
                          GestureDetector(
                            onTap:
                                () => _pickFile(
                                  identityCtrl,
                                  (p) => identityPath = p,
                                ),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: identityCtrl,
                                decoration: _dec(
                                  "Identity Proof",
                                  suffix: const Icon(Icons.upload),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap:
                                () => _pickFile(
                                  addressCtrl,
                                  (p) => addressPath = p,
                                ),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: addressCtrl,
                                decoration: _dec(
                                  "Address Proof",
                                  suffix: const Icon(Icons.upload),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                        twoFieldRow(
                          context,
                          GestureDetector(
                            onTap:
                                () => _pickFile(
                                  agreementCtrl,
                                  (p) => agreementPath = p,
                                ),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: agreementCtrl,
                                decoration: _dec(
                                  "Rent Agreement",
                                  suffix: const Icon(Icons.upload),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap:
                                () =>
                                    _pickFile(imageCtrl, (p) => imagePath = p),
                            child: AbsorbPointer(
                              child: TextField(
                                controller: imageCtrl,
                                decoration: _dec(
                                  "Tenant Image",
                                  suffix: const Icon(Icons.upload),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B2B40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: isSaving ? null : _savePgTenantDocuments,
                            child:
                                isSaving
                                    ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Text(
                                      "SAVE",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF1FB198),
                  size: 60,
                ),
                const SizedBox(height: 16),
                const Text(
                  "Tenant details saved successfully",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B2B40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => PGTenantDetailsScreen(
                              tenantId: widget.tenantId,
                              flatData: widget.flatData,
                            ),
                      ),
                      (route) => false, // 🔥 clears stack
                    );
                  },

                  child: const Text(
                    "OK",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
