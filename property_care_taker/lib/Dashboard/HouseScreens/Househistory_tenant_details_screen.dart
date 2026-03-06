import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseHistoryTenantDetailsScreen extends StatefulWidget {
  final String tenantId;
  final Map<String, dynamic> flatData;

  const HouseHistoryTenantDetailsScreen({
    super.key,
    required this.tenantId,
    required this.flatData,
  });

  @override
  State<HouseHistoryTenantDetailsScreen> createState() =>
      _HouseHistoryTenantDetailsScreenState();
}

class _HouseHistoryTenantDetailsScreenState extends State<HouseHistoryTenantDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  Map<String, dynamic>? tenantData;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    fetchTenantDetails();
  }

  Future<void> fetchTenantDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=${widget.tenantId}",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      log("Tenant Response => ${response.body}");

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        setState(() {
          tenantData = body["data"]["tenant"];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("Error => $e");
      setState(() => isLoading = false);
    }
  }

  String formatDate(String? value) {
    if (value == null) return "";
    return value.contains("T") ? value.split("T").first : value;
  }

  Widget buildRow(String label, String value, {bool isDownload = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isDownload)
                  const Icon(Icons.download, size: 18, color: Colors.green),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1FB198),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (tenantData == null) {
      return const Scaffold(body: Center(child: Text("No Data Found")));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      tenantData?["name"] ?? "Tenant",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
            ),

            /// TAB BAR
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF00A187),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFF00A187),
                tabs: const [
                  Tab(text: "Tenant Details"),
                  
                ],
              ),
            ),

            /// TAB VIEW
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  /// TAB 1 → TENANT DETAILS
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),

                        /// TENANT DETAILS
                        sectionTitle("Tenant Details"),
                        buildRow("Name", tenantData?["name"] ?? ""),
                        buildRow(
                          "Mobile Number",
                          tenantData?["mobileNumber"] ?? "",
                        ),
                        buildRow(
                          "Alternate Number",
                          tenantData?["altMobileNumber"] ?? "",
                        ),
                        buildRow("Email Id", tenantData?["email"] ?? ""),
                        buildRow("Address", tenantData?["address1"] ?? ""),

                        const SizedBox(height: 12),

                        /// FLAT DETAILS (FROM flatData)
                        sectionTitle("Flat Details"),
                        
                        buildRow(
                          "House Name",
                          widget.flatData["houseName"] ?? "",
                        ),
                        buildRow(
                          "Flat Number",
                          widget.flatData["flatNumber"] ?? "",
                        ),
                        buildRow(
                          "Type of Flat",
                          widget.flatData["flatType"] ?? "",
                        ),
                        buildRow(
                          "Address",
                          widget.flatData["ownerAddress"] ?? "",
                        ),

                        const SizedBox(height: 12),

                        /// OTHER DETAILS
                        sectionTitle("Other Details"),
                        buildRow(
                          "Monthly Rent",
                          "Rs. ${tenantData?["monthlyRent"] ?? ""}",
                        ),
                        buildRow(
                          "Joining Date",
                          formatDate(tenantData?["joiningDate"]),
                        ),
                        buildRow(
                          "Leaving Date",
                          formatDate(tenantData?["leavingDate"]),
                        ),
                        buildRow(
                          "Rent Payment Date",
                          formatDate(tenantData?["rentPayDate"]),
                        ),
                        buildRow(
                          "Security Deposit",
                          "Rs. ${tenantData?["securityDeposite"] ?? ""}",
                        ),

                        const SizedBox(height: 12),

                        /// DOCUMENT DETAILS
                        sectionTitle("Document Details"),
                        buildRow(
                          "Aadhar Number",
                          tenantData?["aadhaarNumber"] ?? "",
                        ),
                        buildRow(
                          "Identity Proof",
                          tenantData?["identityProof"] ?? "",
                          isDownload: true,
                        ),
                        buildRow(
                          "Address Proof",
                          tenantData?["addressProof"] ?? "",
                          isDownload: true,
                        ),
                        buildRow(
                          "Rent Agreement",
                          tenantData?["rentAgreement"] ?? "",
                          isDownload: true,
                        ),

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
