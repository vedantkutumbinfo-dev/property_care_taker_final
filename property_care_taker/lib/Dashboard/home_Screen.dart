import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/notifications_screen.dart';
import 'package:property_care_taker/Dashboard/profile_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/setting_screen.dart';
//import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Utils/api_constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String? name;
  String? email;
  String? mobileNumber;
  String? profileImageUrl;

  final List<Widget> _screens = [
    DashboardScreen(),
    PropertyListScreen(),
   // TenantsListScreen(),
    LedgerListScreen(),
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
  print("🔄 Loading user data...");

  final userData = await UserPreferences.getUserData();
  print("📦 UserPreferences Data: $userData");

  final token = userData['token'];
  final brokerId = userData['userId'];

  print("🔑 Token: $token");
  print("🆔 Broker ID: $brokerId");

  setState(() {
    name = userData['name'];
    email = userData['email'];
    mobileNumber = userData['mobileNumber'];
  });

  if (token == null || brokerId == null) {
    print("❌ Token or Broker ID is NULL");
    return;
  }

  final url =
      "${ApiConstants.baseUrl}/broker/profile?id=$brokerId";

  print("🌍 Fetching from URL: $url");

  try {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'x-access-token': token,
      },
    );

    print("📡 Response Status: ${response.statusCode}");
    print("📡 Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final data = decoded['data'];

      print("🖼 profileImage from backend: ${data['profileImage']}");

      setState(() {
        profileImageUrl = data['profileImage'];
      });

      print("✅ Final profileImageUrl state: $profileImageUrl");
    } else {
      print("❌ Failed to fetch profile");
    }
  } catch (e) {
    print("🔥 Exception while fetching profile: $e");
  }
}

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFF0F0F0),

      // Show Drawer only on Dashboard (index 0)
      drawer: _currentIndex == 0 ? _buildDrawer(context) : null,

      // Show AppBar only on Dashboard (index 0)
      //appBar: _currentIndex == 0 ? _buildDashboardAppBar(context) : null,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            if (_currentIndex == 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 56,
                  color: const Color.fromRGBO(31, 177, 152, 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (context) {
                            return GestureDetector(
                              onTap: () {
                                Scaffold.of(context).openDrawer();
                              },
                              child: const Icon(
                                Icons.menu,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),

                      // Title (centered)
                      const Text(
                        'Dashboard',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {},
                          child: Image.asset(
                            "assets/images/dashNotiIcon.png",
                            width: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(
                top: _currentIndex == 0 ? 56.0 : 0, // header height
              ),
              child: IndexedStack(index: _currentIndex, children: _screens),
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: _buildBottomNavigationBar(),
      ),
    );
  }

  // ---------- Drawer ----------
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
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
                        backgroundColor: Colors.grey[300],
                        backgroundImage:
                            profileImageUrl != null &&
                                    profileImageUrl!.isNotEmpty
                                ? NetworkImage(
                                  "http://65.2.125.221:3000$profileImageUrl",
                                )
                                : const AssetImage(
                                      'assets/images/profilePic.png',
                                    )
                                    as ImageProvider,
                      ),
                    ),
                    const SizedBox(width: 41),
                    Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: Text(
                        name ?? '',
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

          // Drawer items with images instead of icons
          _drawerItem(
            leading: Image.asset(
              'assets/images/homeIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Home',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                ),
            selected: true,
          ),
          _drawerItem(
            leading: Image.asset(
              'assets/images/notificationIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Notification',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                ),
          ),
          _drawerItem(
            leading: Image.asset(
              'assets/images/profileIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Profile',
            onPressed: () async {
              final refresh = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
              if (refresh == true) {
                await loadUserData();
                setState(() {});
              }
            },
          ),
          const Divider(
            color: Colors.black,
            thickness: 1, // makes it thin
            height: 1, // reduces vertical space
          ),
          _drawerItem(
            leading: Image.asset(
              'assets/images/propertiesIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'All Properties',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PropertyListScreen(),
                  ),
                ),
          ),
         /* _drawerItem(
            leading: Image.asset(
              'assets/images/tenantIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'All Tenants',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TenantsListScreen(),
                  ),
                ),
          ),*/
          const Divider(
            color: Colors.black,
            thickness: 1, // makes it thin
            height: 1, // reduces vertical space
          ),

          const SizedBox(height: 8),
          _drawerItem(
            leading: Image.asset(
              'assets/images/settingIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Setting',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingScreen(),
                  ),
                ),
          ),
          _drawerItem(
            leading: Image.asset(
              'assets/images/helpIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Help',
            onPressed: () => Navigator.pushNamed(context, '/help'),
          ),
          _drawerItem(
            leading: Image.asset(
              'assets/images/logOutIconDraw.png',
              width: 24,
              height: 24,
            ),
            label: 'Logout',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();

              // Remove only authentication-related data
              await prefs.remove('token');
              await prefs.remove('userId'); // remove other keys if stored

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignInScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------- Drawer Item ----------
  Widget _drawerItem({
    IconData? icon,
    required Widget? leading,
    required String label,
    bool selected = false,
    VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: GestureDetector(
        onTap: onPressed ?? () {},
        child: Padding(
          padding: const EdgeInsets.only(right: 50.0, left: 0.0),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              color:
                  selected
                      ? const Color.fromRGBO(31, 177, 152, 1)
                      : Colors.white,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                if (leading != null)
                  leading
                else if (icon != null)
                  Icon(icon, color: selected ? Colors.white : Colors.black),

                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: EdgeInsets.only(top: 6.h, bottom: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(3, (index) {
          final isSelected = _currentIndex == index;

          final icons = [
            'assets/images/homeIcon.png',
            'assets/images/propertiesIcon.png',
         //  'assets/images/tenentsIcon.png',
            'assets/images/ledgerIcon.png',
          ];

          final selectedIcons = [
            'assets/images/homeIconDark.png',
            'assets/images/propertiesIconDark.png',
          //  'assets/images/tenentsIconDark.png',
            'assets/images/ledgerIconDark.png',
          ];

          return GestureDetector(
            onTap: () => _onTabTapped(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// ICON (bigger, stable)
                SizedBox(
                  height: 35.h, // 🔼 increased size
                  width: 60.w,
                  child: Image.asset(
                    isSelected ? selectedIcons[index] : icons[index],
                    fit: BoxFit.contain,
                  ),
                ),

                /// ARROW SPACE (always reserved)
                SizedBox(
                  height: 16.h,
                  child: Opacity(
                    opacity: isSelected ? 1 : 0, // 👈 key fix
                    child: Icon(
                      Icons.arrow_drop_up,
                      size: 20.sp,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
