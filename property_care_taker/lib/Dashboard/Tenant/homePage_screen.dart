import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/Tenant/help_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/ledger_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/profile_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/tenantSetting_screen.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';


class TenantHomePageScreen extends StatefulWidget {
  final String tenantId;

  const TenantHomePageScreen({super.key, required this.tenantId});

  @override
  State<TenantHomePageScreen> createState() => _TenantHomePageScreenState();
}

class _TenantHomePageScreenState extends State<TenantHomePageScreen> {
  final int _selectedIndex = 0;
  bool isLoading = false;
  String? tenantName;
  String? tenantEmail;
  String? tenantMobile;
  String? profileImageUrl;

  
  @override
  void initState() {
  super.initState();
  _loadTenantData();
}

Future<void> _loadTenantData() async {
  setState(() => isLoading = true);
  final token = await UserPreferences.getToken();

  try {
    final tenantDataFromApi = await fetchTenantProfile(widget.tenantId, token ?? '');
    setState(() {
      tenantData = tenantDataFromApi;
      tenantName = tenantDataFromApi['name'];
      tenantEmail = tenantDataFromApi['email'];
      tenantMobile = tenantDataFromApi['mobileNumber'];
      profileImageUrl = tenantDataFromApi['profileImage'];
    });
  } catch (e) {
    log("Error fetching tenant profile: $e");
  } finally {
    setState(() => isLoading = false);
  }
}

Future<Map<String, dynamic>> fetchTenantProfile(String tenantId, String token) async {
  final response = await http.get(
    Uri.parse("${ApiConstants.tenantProfile}?id=$tenantId"),
    headers: {
      "Content-Type": "application/json",
      'x-access-token': token,
    },
  );

  log("Tenant profile raw response: ${response.body}"); // only log body

  final Map<String, dynamic> responseData = jsonDecode(response.body);

  if (response.statusCode == 200 && responseData['success'] == true) {
    final tenant = responseData['data'] ?? {};
    await UserPreferences.saveUserData(
      userId: tenant['_id'] ?? tenantId,
      token: token,
      name: tenant['name'] ?? '',
      email: tenant['email'] ?? '',
      mobileNumber: tenant['mobileNumber'] ?? '',
    );
    return tenant;
  } else {
    throw Exception(responseData['message'] ?? 'Failed to fetch tenant profile');
  }
}


  Map<String, dynamic>? tenantData;

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TenantHomePageScreen(tenantId: '')),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TenantLedgerScreen()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TenantHelpScreen()),
        );
        break;
    }
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF00A187),
      padding: const EdgeInsets.only(left: 29),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontFamily: 'Poppins',
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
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
                color: Color.fromRGBO(119, 119, 119, 1),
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
              value,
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

  Widget _documentRow(String label, String value, {bool hasIcons = false}) {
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
                color: Color.fromRGBO(119, 119, 119, 1),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (hasIcons) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.visibility, color: Colors.blue, size: 18),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.file_download_outlined,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.file_upload_outlined,
                    color: Colors.red,
                    size: 18,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String selectedImg, String unselectedImg, int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          _selectedIndex == index ? selectedImg : unselectedImg,
          height: 30,
        ),
        _selectedIndex == index
            ? const Icon(Icons.arrow_drop_up, color: Colors.black, size: 40)
            : const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // if (tenantData == null) {
    //   return const Scaffold(
    //     body: Center(child: Text("Failed to load tenant data")),
    //   );
    // }

    return Scaffold(
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 9, top: 25),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundImage:
                              (profileImageUrl != null &&
                                      profileImageUrl!.isNotEmpty)
                                  ? NetworkImage(
                                    "https://pct-backend-production-e752.up.railway.app$profileImageUrl",
                                  )
                                  : const AssetImage(
                                        'assets/images/profileIcon.png',
                                      )
                                      as ImageProvider,
                        ),
                      ),

                      const SizedBox(width: 41),
                      Padding(
                        padding: const EdgeInsets.only(top: 25),
                        child: Text(
                          tenantName ?? tenantData?['tenantName'] ?? "Tenant",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Color.fromRGBO(18, 94, 81, 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                right: 50.0, // keep right padding
                left: 0.0, // remove left padding so it touches screen
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(31, 177, 152, 1),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ), // equal circular edges
                ),
                child: ListTile(
                  leading: Image.asset(
                    'assets/images/profileIcon.png',
                    height: 24,
                  ),
                  title: const Text(
                    'Profile',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TenantProfileScreen(tenantId:widget.tenantId),
                      ),
                    );
                  },
                ),
              ),
            ),

            ListTile(
              leading: Image.asset(
                'assets/images/notificationIconDraw.png',
                height: 24,
              ),
              title: const Text('Notification'),
              onTap: () {},
            ),
            ListTile(
              leading: Image.asset('assets/images/ledger.png', height: 24),
              title: const Text('Ledger'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TenantLedgerScreen()),
                );
              },
            ),
            const Divider(color: Colors.black, thickness: 0.5),
            ListTile(
              leading: SizedBox(
                width: 30, // give a fixed width
                height: 30,
                child: Image.asset("assets/images/settingIconDraw.png"),
              ),
              title: const Text("Setting"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TenantSettingScreenTenant(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TenantHelpScreen()),
                );
              },
            ),
            ListTile(
              leading: SizedBox(
                width: 30,
                height: 30,
                child: Image.asset("assets/images/logOutIconDraw.png"),
              ),
              title: const Text("Logout"),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                );
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ---------- Custom Top Bar ----------
            Builder(
              builder:
                  (context) => Container(
                    color: const Color(0xFF00A187),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Scaffold.of(context).openDrawer();
                          },
                          child: const Icon(
                            Icons.menu,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'INFORMATION',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 35,
                              color: Colors.white,
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  '14',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),

            // ---------- Scrollable Content ----------
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      tenantName ?? "Tenant",
                      style: const TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color.fromRGBO(18, 94, 81, 1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _sectionTitle("Flat Details"),
                    const SizedBox(height: 10),
                    _infoRow("Name", tenantData?['apartmentName'] ?? ''),
                    _infoRow("Wing", tenantData?['wing'] ?? ''),
                    _infoRow("Flat Number", tenantData?['flatNumber'] ?? ''),
                    _infoRow("Type of Flat", tenantData?['typeOfFlat'] ?? ''),
                    _infoRow("Address", tenantData?['address'] ?? ''),

                    const SizedBox(height: 10),
                    _sectionTitle("Other Details"),
                    const SizedBox(height: 10),
                    _infoRow(
                      "Monthly Rent",
                      "Rs. ${tenantData?['monthlyRent'] ?? ''}",
                    ),
                    _infoRow("Joining Date", tenantData?['joiningDate'] ?? ''),
                    _infoRow("Leaving Date", tenantData?['leavingDate'] ?? '-'),
                    _infoRow("Rent Payment Date", tenantData?['rentPaymentDate'] ?? '',),
                    _infoRow("Security Deposit", "Rs. ${tenantData?['securityDeposit'] ?? ''}",),

                    const SizedBox(height: 10),
                    _sectionTitle("Document Details"),
                    const SizedBox(height: 10),
                    _documentRow("Aadhar Number", tenantData?['aadharNumber'] ?? '',),
                    _documentRow("Identity Proof", tenantData?['identityProof'] ?? '', hasIcons: true,),
                    _documentRow("Address Proof", tenantData?['addressProof'] ?? '', hasIcons: true,),
                    _documentRow("Rent Agreement", tenantData?['rentAgreement'] ?? '', hasIcons: true,),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ---------- Bottom Navigation ----------
      bottomNavigationBar: Container(
        height: 70,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => _onItemTapped(0),
              child: _buildNavItem(
                'assets/images/informationIconDark.png',
                'assets/images/informationIcon.png',
                0,
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(1),
              child: _buildNavItem(
                'assets/images/ledgerIconDark.png',
                'assets/images/ledgerIcon.png',
                1,
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(2),
              child: _buildNavItem(
                'assets/images/helpIconDark.png',
                'assets/images/helpIcon.png',
                2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
