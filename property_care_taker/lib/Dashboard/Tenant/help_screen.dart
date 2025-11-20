import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/Tenant/help&suppot_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/homePage_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/ledger_screen.dart';

class TenantHelpScreen extends StatefulWidget {
  const TenantHelpScreen({super.key});

  @override
  State<TenantHelpScreen> createState() => _TenantHelpScreenState();
}

class _TenantHelpScreenState extends State<TenantHelpScreen> {
  final int _selectedIndex = 2;

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => TenantHomePageScreen(tenantId: '',)));
        break;
      case 1:
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => TenantLedgerScreen()));
        break;
      case 2:
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => TenantHelpScreen()));
        break;
    }
  }

  final List<Map<String, dynamic>> complaints = const [
    {
      'message':
          "I have paid for a rent this month, but did not update an account. What should I do?",
      'status': "OPEN",
      'date': "21st Oct 2021"
    },
    {
      'message':
          "I have paid for a rent this month, but did not update an account. What should I do?",
      'status': "OPEN",
      'date': "21st Oct 2021"
    },
    {
      'message':
          "I have paid for a rent this month, but did not update an account. What should I do?",
      'status': "OPEN",
      'date': "21st Oct 2021"
    },
    {
      'message':
          "I have paid for a rent this month, but did not update an account. What should I do?",
      'status': "RESOLVED",
      'date': "21st Oct 2021"
    },
    {
      'message':
          "I have paid for a rent this month, but did not update an account. What should I do?",
      'status': "RESOLVED",
      'date': "21st Oct 2021"
    },
  ];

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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color.fromRGBO(31, 177, 152, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Spacer(),
                  const Text(
                    "HELP",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 10,bottom: 20,right: 20,left: 20),
                itemCount: complaints.length,
                itemBuilder: (context, index) {
                  final complaint = complaints[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            complaint['message'],
                            style: const TextStyle(
                              fontFamily: "Roboto",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    complaint['status'],
                                    style: TextStyle(
                                      fontFamily: "Roboto",
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                      color: complaint['status'] == "OPEN"
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 80),
                                  if (complaint['status'] == "OPEN") ...[
                                    // EDIT Icon Button
                                    GestureDetector(
                                      onTap: () {
                                        print("Edit tapped for index $index");
                                        // Add EDIT logic here
                                      },
                                      child: Image.asset(
                                        'assets/images/editIcon.png',
                                        height: 45,
                                        width: 35 ,
                                      ),
                                    ),
                                    const SizedBox(width: 26),
                                    // RESEND Icon Button
                                    GestureDetector(
                                      onTap: () {
                                        print("Resend tapped for index $index");
                                        // Add RESEND logic here
                                      },
                                      child: Image.asset(
                                        'assets/images/resendIcon.png',
                                        height: 55,
                                        width: 40,
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                              Text(
                                complaint['date'],
                                style: const TextStyle(
                                  fontFamily: "Raleway",
                                  fontWeight: FontWeight.w400,
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A187),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => HelpSupportScreen(),
                        ),
                      );
                  },
                  child: const Text(
                    "+ Complaint",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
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
