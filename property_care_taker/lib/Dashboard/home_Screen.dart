import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/notifications_screen.dart';
import 'package:property_care_taker/Dashboard/profile_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/setting_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  final List<Widget> _screens = const [
    DashboardScreen(),
    PropertyListScreen(),
    TenantsListScreen(),
    LedgerListScreen(),
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final userData = await UserPreferences.getUserData();
    setState(() {
      name = userData['name'];
      email = userData['email'];
      mobileNumber = userData['mobileNumber'];
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      // Show Drawer only on Dashboard (index 0)
      drawer: _currentIndex == 0 ? _buildDrawer(context) : null,

      // Show AppBar only on Dashboard (index 0)
      //appBar: _currentIndex == 0 ? _buildDashboardAppBar(context) : null,

      body: SafeArea(
        child: Column(
          children: [
            if (_currentIndex == 0)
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
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Scaffold.of(context).openDrawer();
                            },
                            child: const Icon(
                              Icons.menu,
                              size: 30,
                              color: Colors.white,
                            ),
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
                            onTap: () {
                            },
                            child: Image.asset("assets/images/dashNotiIcon.png"),
                            ),
                          ),
                      ],
                    ),
                  ),
            ),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomNavigationBar(),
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
                    const Padding(
                      padding: EdgeInsets.only(left: 9, top: 25),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage:
                            AssetImage('assets/images/profilePic.png'),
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
          _drawerItem(icon: Icons.home, label: 'Home', selected: true),
          _drawerItem(
            icon: Icons.notifications_none,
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
            icon: Icons.person_outline,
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

          _drawerItem(
            icon: Icons.apartment_outlined,
            label: 'All Properties',
            onPressed: () => Navigator.pushNamed(context, '/properties'),
          ),
          _drawerItem(
            icon: Icons.people_outline,
            label: 'All Tenants',
            onPressed: () => Navigator.pushNamed(context, '/tenants'),
          ),
          const SizedBox(height: 8),
          _drawerItem(
            icon: Icons.settings_outlined,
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
            icon: Icons.help_outline,
            label: 'Help',
            onPressed: () => Navigator.pushNamed(context, '/help'),
          ),
          _drawerItem(
            icon: Icons.logout,
            label: 'Logout',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('token');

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

  // ---------- AppBar ----------
  // AppBar _buildDashboardAppBar(BuildContext context) {
  //   return AppBar(
  //     backgroundColor: const Color(0xFF1FB198),
  //     title: const Text("Dashboard"),
  //     centerTitle: true,
  //     leading: Builder(
  //       builder: (context) => IconButton(
  //         icon: const Icon(Icons.menu),
  //         onPressed: () => Scaffold.of(context).openDrawer(),
  //       ),
  //     ),
  //     actions: [
  //       Stack(
  //         alignment: Alignment.topRight,
  //         children: [
  //           IconButton(
  //             icon: const Icon(Icons.notifications, color: Colors.white),
  //             onPressed: () {},
  //           ),
  //           Positioned(
  //             right: 10,
  //             child: Container(
  //               padding: const EdgeInsets.all(2),
  //               decoration: const BoxDecoration(
  //                 color: Colors.red,
  //                 shape: BoxShape.circle,
  //               ),
  //               child: const Text(
  //                 '14',
  //                 style: TextStyle(fontSize: 10, color: Colors.white),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // ---------- Drawer Item ----------
  Widget _drawerItem({
    required IconData icon,
    required String label,
    bool selected = false,
    VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: GestureDetector(
        onTap: onPressed ?? () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1FB198) : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? Colors.white : Colors.black),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(color: selected ? Colors.white : Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Bottom Navigation ----------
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
                    ? const Icon(Icons.arrow_drop_up,
                        color: Colors.black, size: 20)
                    : const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }
}
