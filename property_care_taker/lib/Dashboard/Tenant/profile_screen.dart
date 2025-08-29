import 'package:flutter/material.dart';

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

  Widget _buildNavItem(String selectedImg, String unselectedImg, int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Icon Image (selected or unselected)
        Image.asset(
          _selectedIndex == index ? selectedImg : unselectedImg,
          height: 30,
        ),

        // Pointer arrow under icon (only when selected)
        _selectedIndex == index
            ? const Icon(Icons.arrow_drop_up, color: Colors.black, size: 40)
            : const SizedBox(height: 24),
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
            // Top bar
            Container(
              color: Color.fromRGBO(31, 177, 152, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Spacer(),
                  const Text(
                    "PROFILE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.close, color: Colors.white),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Profile Picture
            Stack(
              alignment: Alignment.topRight,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('assets/images/profilePic.png'),
                ),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 18,
                  child: Image.asset("assets/images/profileCamera.png"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              "Rajat Shahu",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 20),

            // Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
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
            const SizedBox(height: 20),

            // Edit Button
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color.fromRGBO(31, 177, 152, 0.7), Color.fromRGBO(31, 177, 152, 1), Color.fromRGBO(31, 177, 152, 0.7)], 
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "EDIT",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Bottom Image
            Expanded(child: Image.asset('assets/images/tenantProfileIcon.png')),
          ],
        ),
      ),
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
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 14)),
          ),
          const Text(":", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 10),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
