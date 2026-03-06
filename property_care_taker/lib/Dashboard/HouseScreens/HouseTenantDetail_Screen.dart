import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/Apartmenttenant_ledger_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/document_viewer_screen.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/TenantIssue.dart';

import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseTenantDetailsScreen extends StatefulWidget {
  final String tenantId;
  final Map<String, dynamic> flatData;

  const HouseTenantDetailsScreen({
    super.key,
    required this.tenantId,
    required this.flatData,
  });

  @override
  State<HouseTenantDetailsScreen> createState() =>
      _HouseTenantDetailsScreenState();
}

class _HouseTenantDetailsScreenState extends State<HouseTenantDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, dynamic> tenantData = {};
  Map<String, dynamic> flatData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    log("PASSED FLAT DATA => ${widget.flatData}"); // ✅ ADD THIS LINE

    /// 🔹 TWO TABS NOW
    _tabController = TabController(length: 3, vsync: this);

    fetchTenantDetails();
  }

  // ------------------ API CALL (HOUSE) ------------------

  Future<void> fetchTenantDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=${widget.tenantId}",
      );

      log("Fetching HOUSE tenant details => $url");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      log("House Tenant API Response => ${response.body}");

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        final data = body["data"];
        final tenant = data["tenant"];

        setState(() {
          tenantData = tenant ?? {};
          flatData = widget.flatData; // 👈 DIRECTLY USE PASSED FLAT
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("House tenant fetch error => $e");
      setState(() => isLoading = false);
    }
  }

  // ------------------ HELPERS ------------------

  String removeTime(String? value) {
    if (value == null || value.isEmpty) return '';
    return value.contains('T') ? value.split('T').first : value;
  }

  Widget buildDetailRow(String label, String key) {
    final value = tenantData[key] ?? flatData[key] ?? '';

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
          const SizedBox(width: 10, child: Text(":")),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Text(
              removeTime(value.toString()),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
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

    log("Opening HOUSE document => $fullUrl");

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
        crossAxisAlignment: CrossAxisAlignment.center,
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
            child:
                filePath == null || filePath.isEmpty
                    ? const Text("-")
                    : Row(
                      children: [
                        Expanded(
                          child: Text(
                            filePath.split('/').last,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.remove_red_eye,
                            color: Color(0xFF1FB198),
                          ),
                          onPressed: () => _openDocument(filePath),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Widget buildRentPaymentRangeRow() {
    final start = tenantData["startRentPayDate"];
    final end = tenantData["endRentPayDate"];

    String formatted = "-";

    if ((start != null && start.toString().isNotEmpty) &&
        (end != null && end.toString().isNotEmpty)) {
      formatted =
          "${removeTime(start.toString())} - ${removeTime(end.toString())}";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(flex: 4, child: Text("Rent Payment Date")),
          const SizedBox(width: 10, child: Text(":")),
          const SizedBox(width: 20),
          Expanded(flex: 5, child: Text(formatted)),
        ],
      ),
    );
  }

  Widget buildProfileImageRow() {
    final String? imagePath = tenantData["profileImage"];

    if (imagePath == null || imagePath.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
        child: Row(
          children: const [
            Text(
              "Profile Image",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(width: 10),
            Text(": -"),
          ],
        ),
      );
    }

    final fullUrl = "${ApiConstants.fileBaseUrl}$imagePath";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Profile Image",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: GestureDetector(
              onTap: () => _openDocument(imagePath),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  fullUrl,
                  height: 140,
                  width: 140,
                  fit: BoxFit.cover,
                ),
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
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: const Color(0xFF00A187),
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
                    "${flatData["houseName"] ?? ""} | "
                    "${flatData["flatNumber"] ?? ""} | "
                    "${flatData["wing"] ?? ""}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              color: Colors.white,
              child: Center(
                child: Text(
                  tenantData["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00A187),
                  ),
                ),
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
                Tab(text: "Tenant Issue"), // ✅ NEW TAB
                Tab(text: "Ledger"),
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

                        _sectionTitle("Flat Details"),
                        buildDetailRow("House Name", "houseName"),
                        buildDetailRow("Type of Flat", "flatType"),
                        buildDetailRow("Flat Number", "flatNumber"),
                        buildDetailRow("Address", "houseAddress1"),
                        buildDetailRow("Address 2", "houseAddress2"),

                        const SizedBox(height: 10),

                        _sectionTitle("Other Details"),
                        buildDetailRow("Monthly Rent", "monthlyRent"),
                        buildDetailRow("Joining Date", "joiningDate"),
                        buildRentPaymentRangeRow(),
                        buildDetailRow("Security Deposit", "securityDeposite"),

                        const SizedBox(height: 10),

                        _sectionTitle("Document Details"),

                        buildProfileImageRow(), // ✅ ADD THIS FIRST

                        buildDetailRow("Aadhaar Number", 'aadhaarNumber'),
                        buildDocumentRow("Identity Proof", "identityProof"),
                        buildDocumentRow("Address Proof", "addressProof"),
                        buildDocumentRow("Rent Agreement", "rentAgreement"),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),

                  HouseTenantIssueTab(
                    flatId: flatData["flatId"]?.toString() ?? "",
                  ),
                  TenantLedgerScreen(tenantId: widget.tenantId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
