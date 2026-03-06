import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/PGRoomDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/document_viewer_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:url_launcher/url_launcher.dart';

class PGTenantDetailsScreen extends StatefulWidget {
  final String tenantId;
  final Map<String, dynamic> flatData;

  const PGTenantDetailsScreen({
    super.key,
    required this.tenantId,
    required this.flatData,
  });

  @override
  State<PGTenantDetailsScreen> createState() => _PGTenantDetailsScreenState();
}

class _PGTenantDetailsScreenState extends State<PGTenantDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _buildRentRange() {
 final start = val(tenantData, "startRentPayDate");
final end = val(tenantData, "endRentPayDate");

  if (start.isEmpty && end.isEmpty) return "-";

  return "${formatDate(start)} - ${formatDate(end)}";
}

  Map<String, dynamic> tenantData = {};
  late Map<String, dynamic> flatData;
  bool isLoading = true;

  String formatDate(String isoDate) {
    if (isoDate.isEmpty) return "-";

    try {
      final date = DateTime.parse(isoDate);
      return "${date.day.toString().padLeft(2, '0')}/"
          "${date.month.toString().padLeft(2, '0')}/"
          "${date.year}";
    } catch (e) {
      return isoDate.split("T").first;
    }
  }

  @override
  void initState() {
    log("PG FLAT DATA => ${widget.flatData}");
    super.initState();
    flatData = widget.flatData;
    _tabController = TabController(length: 3, vsync: this);
    fetchTenantDetails();
  }

  // -------------------- API CALL --------------------
  Future<void> fetchTenantDetails() async {
    
    try {
      
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=${widget.tenantId}",
      );
      log("TENANT DATA FULL → $tenantData");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      log("Tenant Details API: ${response.body}");

      final res = jsonDecode(response.body);

      if (response.statusCode == 200 && res["success"] == true) {
        final data = res["data"];
        final tenant = data["tenant"] ?? {};

        setState(() {
          tenantData = tenant;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("Error: $e");
      setState(() => isLoading = false);
    }
  }

  // -------------------- UI HELPERS --------------------
  Widget sectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1FB198),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value.isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

 Widget documentRow(String label, String file) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),
        const Text(":"),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: Text(
            file.isEmpty ? "-" : file.split('/').last,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget buildProfileImageRow() {
    final String? imagePath = tenantData["profileImage"];

    if (imagePath == null || imagePath.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: const [
            Text(
              "Profile Image",
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            SizedBox(width: 10),
            Text(": -"),
          ],
        ),
      );
    }

    final fullUrl = "${ApiConstants.fileBaseUrl}$imagePath";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Profile Image                   :",
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Center(
            child: GestureDetector(
              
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

  String val(Map data, String key) => data[key]?.toString() ?? "";

  // -------------------- BUILD --------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PropertyListScreen(),
                        ),
                        (route) => false, // 🔥 clears stack
                      );
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        val(tenantData, "name").toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
                Tab(text: "Tenant Details"),
                Tab(text: "Tenant Issue"),
                Tab(text: "Ledger"),
              ],
            ),

            // TAB CONTENT
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // TENANT DETAILS TAB
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionTitle("Tenant Details"),
                        detailRow("Name", val(tenantData, "name")),
                        detailRow(
                          "Mobile Number",
                          val(tenantData, "mobileNumber"),
                        ),
                        detailRow(
                          "Alternate Number",
                          val(tenantData, "altMobileNumber"),
                        ),
                        detailRow("Email Id", val(tenantData, "email")),
                        detailRow("Address", val(tenantData, "address1")),

                        const SizedBox(height: 8),

                        sectionTitle("Flat Details"),
                        detailRow("PG Name", val(flatData, "pgName")),
                        detailRow("Wing", val(flatData, "wing")),
                        detailRow("Flat Number", val(flatData, "flatNumber")),
                        detailRow("Flat Type", val(flatData, "flatType")),
                        detailRow("Room Number", val(flatData, "roomNumber")),
                        detailRow("Bed Number", val(flatData, "bedNumber")),
                        detailRow("Address 1", val(flatData, "pgAddress1")),
                        detailRow("Address 2", val(flatData, "pgAddress2")),

                        const SizedBox(height: 8),

                        sectionTitle("Other Details"),
                        detailRow(
                          "Monthly Rent",
                          val(tenantData, "monthlyRent"),
                        ),
                        detailRow(
                          "Joining Date",
                          formatDate(val(tenantData, "joiningDate")),
                        ),

                        detailRow(
  "Rent Payment Date",
  _buildRentRange(),
),

                        detailRow(
                          "Security Deposit",
                          val(tenantData, "securityDeposite"),
                        ),

                        const SizedBox(height: 8),

                        sectionTitle("Document Details"),
                        detailRow(
                          "Aadhar Number",
                          val(tenantData, "aadhaarNumber"),
                        ),
                        documentRow(
                          "Identity Proof",
                          val(tenantData, "identityProof"),
                        ),
                        documentRow(
                          "Address Proof",
                          val(tenantData, "addressProof"),
                        ),
                        documentRow(
                          "Rent Agreement",
                          val(tenantData, "rentAgreement"),
                        ),

                        buildProfileImageRow(),
                        const SizedBox(height: 16),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  const Center(child: Text("No issues raised")),
                  const Center(child: Text("Ledger details will appear here")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
