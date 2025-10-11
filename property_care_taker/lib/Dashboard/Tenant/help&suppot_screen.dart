import 'package:flutter/material.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildNavItem(String selectedImg, String unselectedImg, int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          _selectedIndex == index ? selectedImg : unselectedImg,
          height: 28,
        ),
        _selectedIndex == index
            ? const Icon(Icons.arrow_drop_up, color: Colors.black, size: 28)
            : const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

  // ✅ Custom Top bar (instead of AppBar)
body: Column(
  children: [
    SafeArea( // makes sure it adjusts to the very top safely
      child: Container(
        height: 60,
        color: const Color(0xFF1FB198),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            const SizedBox(width: 120),
            const Text(
              "HELP & SUPPORT",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),


          // ✅ Rest of your scrollable body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tenant Name
                  const Text(
                    "Tenant Name",
                    style: TextStyle(color: Color(0xFF777777), fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField("Rajat Shahu"),

                  const SizedBox(height: 15),

                  // Mobile Number
                  const Text(
                    "Mobile Number",
                    style: TextStyle(color: Color(0xFF777777), fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField("+91 88888 88888", showIcon: true),

                  const SizedBox(height: 15),

                  // Property Name
                  const Text(
                    "Property Name",
                    style: TextStyle(color: Color(0xFF777777), fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField("Pawansut Apartment", showIcon: true),

                  const SizedBox(height: 15),

                  // Flat number
                  const Text(
                    "Flat number",
                    style: TextStyle(color: Color(0xFF777777), fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  _buildTextField("F 101", showIcon: true),

                  const SizedBox(height: 20),

                  // Comment Section
                  const Text(
                    "COMMENT",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color.fromRGBO(18, 94, 81, 1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 120,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FB198)),
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: const TextField(
                      maxLines: 5,
                      decoration: InputDecoration.collapsed(hintText: ""),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Send Button
                  Center(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1FB198),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        "SEND",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // ✅ Bottom Nav Bar
      bottomNavigationBar: Container(
        height: 60,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => _onItemTapped(0),
              child: SizedBox(
                width: 100,
                child: Center(
                  child: _buildNavItem(
                    'assets/images/informationIconDark.png',
                    'assets/images/informationIcon.png',
                    0,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(1),
              child: SizedBox(
                width: 100,
                child: Center(
                  child: _buildNavItem(
                    'assets/images/ledgerIconDark.png',
                    'assets/images/ledgerIcon.png',
                    1,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(2),
              child: SizedBox(
                width: 100,
                child: Center(
                  child: _buildNavItem(
                    'assets/images/helpIconDark.png',
                    'assets/images/helpIcon.png',
                    2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String value, {bool showIcon = false}) {
    TextEditingController _controller = TextEditingController(text: value);
    bool isEditing = false; // track if the field is editable

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade400)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  readOnly: !isEditing,
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
              if (showIcon)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isEditing = !isEditing; // toggle editing
                    });
                  },
                  child: Image.asset(
                    'assets/images/Edit.png',
                    width: 18,
                    height: 18,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}