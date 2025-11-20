  import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/Tenant/help_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/homePage_screen.dart';

class TenantLedgerScreen extends StatefulWidget {
  const TenantLedgerScreen({super.key});

  @override
  State<TenantLedgerScreen> createState() => _TenantLedgerScreenState();
}

class _TenantLedgerScreenState extends State<TenantLedgerScreen> {
  final int _selectedIndex = 1;

  final List<Map<String, String>> ledgerData = [
    {"month": "March", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Feb", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Jan", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Dec", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Nov", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Oct", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Sept", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Aug", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "July", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "June", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "May", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "April", "due": "20,000", "payment": "20,000", "balance": "20,000"},
  ];
  
  void _onItemTapped(int index) {
  switch (index) {
    case 0:
      Navigator.push(context, MaterialPageRoute(builder: (_) => TenantHomePageScreen(tenantId: '',)));
      break;
    case 1:
      Navigator.push(context, MaterialPageRoute(builder: (_) => TenantLedgerScreen()));
      break;
    case 2:
      Navigator.push(context, MaterialPageRoute(builder: (_) => TenantHelpScreen()));
      break;
  }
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
                      "LEDGER",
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
            const SizedBox(height: 10),
            const Text(
              "2021-2022",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: "Poppins",
              ),
            ),
            const SizedBox(height: 10),
            Container(
              color: Colors.teal,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      flex: 2,
                      child: Text("Month",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text("Due",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text("Payment",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text("Balance",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: ledgerData.length,
                itemBuilder: (context, index) {
                  final data = ledgerData[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.3))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(flex: 2, child: Text(data["month"]!, style: const TextStyle(fontFamily: "Poppins"))),
                        Expanded(child: Text(data["due"]!, style: const TextStyle(fontFamily: "Poppins"))),
                        Expanded(child: Text(data["payment"]!, style: const TextStyle(fontFamily: "Poppins"))),
                        Expanded(child: Text(data["balance"]!, style: const TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.bold))),
                      ],
                    ),
                  );
                },
              ),
            ),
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
