import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/Tenant/editProfile_screen.dart';

class TenantProfileScreen extends StatefulWidget {
  const TenantProfileScreen({super.key});

  @override
  State<TenantProfileScreen> createState() => _TenantProfileScreenState();
}

class _TenantProfileScreenState extends State<TenantProfileScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildNavItem(String darkIcon, String lightIcon, int index) {
    bool isSelected = _selectedIndex == index;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: Image.asset(
              isSelected ? darkIcon : lightIcon,
              height: 60, // ⬅️ increased size
              width: 60, // ⬅️ increased size
            ),
          ),
        ),
        Icon(
          Icons.arrow_drop_up,
          size: 30, // ⬅️ arrow also bigger to match
          color: isSelected ? Colors.black : Colors.transparent,
        ),
        const SizedBox(height: 2),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Top Bar
            Container(
              color: const Color(0xFF1FB198),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),

                  const Spacer(),

                  const SizedBox(width: 24),

                  const Text(
                    "PROFILE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),

                  const Spacer(),

                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  const EditProfilePage(), 
                        ),
                      );
                    },
                    child: const Text(
                      "EDIT",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ✅ Profile Picture with Camera
            Stack(
              alignment: Alignment.topRight,
              children: [
                const CircleAvatar(
                  radius: 55,
                  backgroundImage: AssetImage('assets/images/profilePic.png'),
                ),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 18,
                  child: Image.asset(
                    "assets/images/profileCamera.png",
                    height: 30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              "Rajat Shahu",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),

            const SizedBox(height: 25),

            // ✅ Heading above Profile Details
            Padding(
              padding: const EdgeInsets.only(right: 305),
              child: const Text(
                "PROFILE ",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(81, 94, 81, 1), //rgba(18, 94, 81, 1)
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ✅ Profile Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                children: const [
                  ProfileRow(label: "Name", value: "Rajat Shahu"),
                  ProfileRow(label: "Mobile Number", value: "+91 88888 88888"),
                  ProfileRow(
                    label: "Alternate Number",
                    value: "+91 55555 55555",
                  ),
                  ProfileRow(label: "Email Id", value: "admin@gmail.com"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Image.asset(
                'assets/images/tenantProfileIcon.png',
                height: 350,
                width: 400,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),

      // ✅ Bottom Navigation
      bottomNavigationBar: Container(
        height: 70,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => _onItemTapped(0),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/informationIconDark.png',
                  'assets/images/informationIcon.png',
                  0,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(1),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/ledgerIconDark.png',
                  'assets/images/ledgerIcon.png',
                  1,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(2),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/helpIconDark.png',
                  'assets/images/helpIcon.png',
                  2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileRow extends StatelessWidget {
  final String label;
  final String value;
  const ProfileRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 130, // ✅ match spacing from SS
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          const Text(":", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}