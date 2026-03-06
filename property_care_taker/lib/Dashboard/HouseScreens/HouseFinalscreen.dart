import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseTenentFinalScreen extends StatefulWidget {
  final String tenantId;
  final String propertyId;
  final Map<String, dynamic> flatData;

  const HouseTenentFinalScreen({
    super.key,
    required this.tenantId,
    required this.propertyId,
    required this.flatData,
  });

  @override
  State<HouseTenentFinalScreen> createState() =>
      _HouseTenentFinalScreenState();
}

class _HouseTenentFinalScreenState
    extends State<HouseTenentFinalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  Map<String, dynamic> tenantData = {};
  late Map<String, dynamic> flatData;
  bool isLoading = true;

  String removeTime(String? value) {
    if (value == null || value.isEmpty) return '';
    if (value.contains('T')) {
      return value.split('T').first; // yyyy-MM-dd
    }
    return value;
  }

  @override
  void initState() {
    super.initState();

    log("🔥 Received flatData in TenentFinalScreen:");
    log(widget.flatData.toString());

    flatData = widget.flatData; // ✅ USE PASSED DATA
    _tabController = TabController(length: 1, vsync: this);
    fetchTenantAndFlatData();
    log("TENANT DATA => $tenantData");
    log("START DATE => ${tenantData["startRentPayDate"]}");
log("END DATE => ${tenantData["endRentPayDate"]}");
  }

  Future<void> fetchTenantAndFlatData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";

      if (token.isEmpty) {
        log("No token found in SharedPreferences");
        setState(() => isLoading = false);
        return;
      }

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=${widget.tenantId}",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      log("API Response: ${response.body}");

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        final data = responseData['data'];
        final tenant = data['tenant'] ?? {};
        final propertyList = data['properties'] ?? [];

        setState(() {
          tenantData = tenant;

          isLoading = false;
        });

        log("TENANT DATA => $tenantData");

        // Save minimal tenant data to shared prefs if needed
      } else {
        log(" Failed: ${responseData['message']}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      log(" Exception: $e");
      setState(() => isLoading = false);
    }
  }

  Future<Map<String, dynamic>?> fetchPropertyDetails() async {
    try {
      final token = await UserPreferences.getToken();
      final propertyId = widget.propertyId;
      final url = Uri.parse("${ApiConstants.fetchPropertyById}?id=$propertyId");

      log(propertyId);
      log("📡 Fetching property details from: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "x-access-token": token ?? "",
        },
      );
      log("Property API Response: ${response.body}");
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        log("Property Details: ${data['data']}");
        return data['data'];
      } else {
        log(" Failed to fetch property: ${data['message']}");
        return null;
      }
    } catch (e) {
      log(" Error fetching property details: $e");
      return null;
    }
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PropertyListScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TenantsListScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LedgerListScreen()),
        );
        break;
    }
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(4, (index) {
          final isSelected = _currentIndex == index;
          final List<String> icons = [
            'assets/images/homeIcon.png',
            'assets/images/propertiesIcon.png',
            'assets/images/tenentsIcon.png',
            'assets/images/ledgerIcon.png',
          ];
          final List<String> selectedIcons = [
            'assets/images/homeIconDark.png',
            'assets/images/propertiesIconDark.png',
            'assets/images/tenentsIconDark.png',
            'assets/images/ledgerIconDark.png',
          ];

          return GestureDetector(
            onTap: () => _onTabTapped(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isSelected ? selectedIcons[index] : icons[index],
                  width: 33,
                  height: 44,
                ),
                const SizedBox(height: 4),
                isSelected
                    ? const Icon(
                      Icons.arrow_drop_up,
                      color: Colors.black,
                      size: 20,
                    )
                    : const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget buildDetailRow(String label, String key) {
    final value =
        tenantData[key] ??
        flatData[key] ??
        ''; // Will first try tenantData, then flatData
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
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
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Text(
              removeTime(value.toString()),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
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
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          flex: 4,
          child: Text(
            "Rent Payment Date",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(
          width: 10,
          child: Text(
            ":",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 5,
          child: Text(
            formatted,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget buildDocumentRow(String label, String key) {
    final value = tenantData[key] ?? '';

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
            child:
                value.isNotEmpty
                    ? GestureDetector(
                      onTap: () {
                        final fullUrl = "${ApiConstants.fileBaseUrl}$value";
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => Scaffold(
                                  appBar: AppBar(title: Text(label)),
                                  body: Center(child: Image.network(fullUrl)),
                                ),
                          ),
                        );
                      },
                      child: const Text(
                        "View Document",
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    )
                    : const Text("Not Uploaded"),
          ),
        ],
      ),
    );
  }

  Widget buildProfileImageRow() {
    final imagePath = tenantData['profileImage'] ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Profile Image              :",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child:
                imagePath.isNotEmpty
                    ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        "${ApiConstants.fileBaseUrl}$imagePath",
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                    )
                    : const Text(""),
          ),
        ],
      ),
    );
  }

  String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    final date = DateTime.tryParse(isoDate);
    if (date == null) return '';

    final day = date.day;
    final suffix =
        (day >= 11 && day <= 13)
            ? 'th'
            : {1: 'st', 2: 'nd', 3: 'rd'}[day % 10] ?? 'th';

    final month =
        [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ][date.month];

    return '$day$suffix $month ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  color: const Color(0xFF00A187),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => ApartmentFlatDisplayListScreen(
                                      propertyId: widget.propertyId,
                                      propertyName:
                                          flatData[''] ?? '',
                                    ),
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.arrow_back,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        flatData['houseName'] ?? '',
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
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF1FB198),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF1FB198),
                    tabs: const [Tab(text: "Tenant Details")],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              color: const Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "Tenant Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            buildDetailRow("Name", 'name'),
                            buildDetailRow("Mobile Number", 'mobileNumber'),
                            buildDetailRow(
                              "Alternate Number",
                              'altMobileNumber',
                            ),
                            buildDetailRow("Email Id", 'email'),
                            buildDetailRow("Address", 'address1'),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              color: const Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "Flat Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            buildDetailRow("House Name", 'houseName'),
                            buildDetailRow("Type of Flat", 'flatType'),
                            buildDetailRow("Flat Number", 'flatNumber'),
                            buildDetailRow("Address1", 'houseAddress1'),
                            buildDetailRow("Address2", 'houseAddress2'),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              color: const Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "Other Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            buildDetailRow("Monthly Rent", 'monthlyRent'),
                            buildDetailRow("Joining Date", 'joiningDate'),
                            buildRentPaymentRangeRow(),
                            buildDetailRow(
                              "Security Deposit",
                              'securityDeposite',
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              color: const Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "Document Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            buildDetailRow("Aadhaar Number", 'aadhaarNumber'),
                            buildDetailRow("Identity Proof", 'identityProof'),
                            buildDetailRow("Address Proof", 'addressProof'),
                            buildDetailRow("Rent Agreement", 'rentAgreement'),
                            buildProfileImageRow(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }
}
