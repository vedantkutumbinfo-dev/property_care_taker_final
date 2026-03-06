import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/PGTenantIssue.dart';

import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/document_viewer_screen.dart';

class PGHistoryTenantDetailScreen extends StatefulWidget {
  final String tenantId;
  final String pgId;
  final Map<String, dynamic> flatData;
  final String roomId;
  final int roomNumber;
  final Map<String, dynamic> bedData;
  

  const PGHistoryTenantDetailScreen({
    super.key,
    required this.tenantId,
    required this.pgId,
    required this.flatData,
    required this.roomId,
    required this.roomNumber,
    required this.bedData,
  });

  @override
  State<PGHistoryTenantDetailScreen> createState() => PGHistoryTenantDetailScreenState();
}

class PGHistoryTenantDetailScreenState extends State<PGHistoryTenantDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, dynamic> tenantData = {};

  bool isLoading = true;
  String currentBedId = "";

  @override
  void initState() {
    super.initState();
    log("FLAT DATA FULL => ${widget.flatData}");

   currentBedId = widget.bedData["_id"] ?? "";
    log("FOUND BED ID => $currentBedId");

    /// 🔹 TWO TABS
    _tabController = TabController(length: 1, vsync: this);
    fetchTenantDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ------------------ API CALL (PG) ------------------

  Future<void> fetchTenantDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=${widget.tenantId}",
      );

      log("Fetching PG tenant details => $url");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        final tenant = body["data"]["tenant"];

        log("FLAT DATA RECEIVED => ${widget.flatData}");
        log("FLAT DATA KEYS => ${widget.flatData.keys}");
        setState(() {
          tenantData = tenant ?? {};

          isLoading = false;
        });
      }
    } catch (e) {
      log("PG tenant fetch error => $e");
      setState(() => isLoading = false);
    }
  }

  // ------------------ HELPERS ------------------

  String removeTime(String? value) {
    if (value == null || value.isEmpty) return '';
    return value.contains('T') ? value.split('T').first : value;
  }

  Widget buildDetailRow(String label, String key) {
    dynamic value;

    if (tenantData[key] != null && tenantData[key].toString().isNotEmpty) {
      value = tenantData[key];
    } else if (widget.flatData[key] != null &&
        widget.flatData[key].toString().isNotEmpty) {
      value = widget.flatData[key];
    } else if (key == "roomNumber") {
      value = widget.roomNumber;
    } else if (key == "bedNumber") {
      value = widget.bedData["bedNumber"];
    } else {
      value = "";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: Text(label)),
          const SizedBox(width: 10, child: Text(":")),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Text(
              value == null || value.toString().isEmpty
                  ? "-"
                  : removeTime(value.toString()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1FB198),
      padding: const EdgeInsets.only(left: 30, top: 6, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }

  // ------------------ LEDGER HELPERS ------------------

  Widget ledgerHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFF1FB198),
      child: Row(
        children: const [
          Expanded(child: Text("Month", style: TextStyle(color: Colors.white))),
          Expanded(
            child: Text(
              "Due",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            child: Text(
              "Payment",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            child: Text(
              "Balance",
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget ledgerRow(String month, String due, String paid, String balance) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(month)),
          Expanded(child: Text(due, textAlign: TextAlign.center)),
          Expanded(child: Text(paid, textAlign: TextAlign.center)),
          Expanded(child: Text(balance, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  void _openDocument(String path) {
    final fullUrl = "${ApiConstants.fileBaseUrl}$path";

    log("Opening PG document => $fullUrl");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DocumentViewerScreen(url: fullUrl)),
    );
  }

 Widget buildDocumentRow(String label, String key) {
  final String? filePath = tenantData[key];

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const Text(":"),
        const SizedBox(width: 12),
        Expanded(
          flex: 5,
          child: Text(
            filePath == null || filePath.isEmpty ? "-" : filePath,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}


 

  // ------------------ UI ------------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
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
                      child: const Icon(
                        Icons.arrow_back,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    "${widget.flatData["pgName"]} | Flat ${widget.flatData["flatNumber"]} | Room ${widget.roomNumber}",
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

            // TABS
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1FB198),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1FB198),
              tabs: const [
                Tab(text: "Tenant Details"),
                
              ],
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ---------------- TAB 1 : DETAILS ----------------
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle("Tenant Details"),
                        buildDetailRow("Name", "name"),
                        buildDetailRow("Mobile Number", "mobileNumber"),
                        buildDetailRow("Alternate Number", "altMobileNumber"),
                        buildDetailRow("Email Id", "email"),
                        buildDetailRow("Address", "address1"),

                        const SizedBox(height: 10),

                        _sectionTitle("PG / Room Details"),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 6,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(flex: 4, child: Text("PG Name")),
                              const SizedBox(width: 10, child: Text(":")),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 5,
                                child: Text(widget.flatData["pgName"] ?? "-"),
                              ),
                            ],
                          ),
                        ),
                        buildDetailRow("Wing", "wing"),
                        buildDetailRow("Flat Number", "flatNumber"),
                        buildDetailRow("Flat Type", "flatType"),
                        buildDetailRow("Room Number", "roomNumber"),
                        buildDetailRow("Bed Number", "bedNumber"),
                        buildDetailRow("Address1", "pgAddress1"),
                        buildDetailRow("Address2", "pgAddress2"),

                        const SizedBox(height: 10),

                        _sectionTitle("Other Details"),
                        buildDetailRow("Monthly Rent", "monthlyRent"),
                        buildDetailRow("Joining Date", "joiningDate"),
                        buildDetailRow("Rent Payment Date", "rentPayDate"),
                        buildDetailRow("Security Deposit", "securityDeposite"),

                        const SizedBox(height: 10),

                        _sectionTitle("Document Details"),

                        // ✅ ADD THIS FIRST
                        buildDocumentRow("Aadhaar Numaber", "aadhaarNumber"),
                        buildDocumentRow("Identity Proof", "identityProof"),
                        buildDocumentRow("Address Proof", "addressProof"),
                        buildDocumentRow("Rent Agreement", "rentAgreement"),

                        

                        const SizedBox(height: 30),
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
}
