import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(1),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Overall Payment Summary",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "INR 50,00,000",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.arrow_left),
                      label: Text("Dec 21"),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Color(0xFF1FB198),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(4),
                            bottomRight: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Rent Paid\nINR 35,00,000",
                      style: TextStyle(color: Color(0xFF1FB198)),
                    ),
                    Text(
                      "Balance\nINR 15,00,000",
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset("assets/images/homeGraph.png"),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(color: Colors.white),
            child: Column(
              children: [
                Image.asset("assets/images/homePieChart.png"),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(color: Colors.white),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickService(Icons.qr_code, "Share QR", () {}, Color.fromRGBO(31, 177, 152, 1)),
                _quickService(Icons.add_business, "+ Property", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
                  );
                }, Color.fromRGBO(31, 177, 152, 1)),
                _quickService(Icons.person_add_alt, "+Tenant", () {}, Color.fromRGBO(31, 177, 152, 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _quickService(IconData icon, String label, VoidCallback onPressed, Color iconColor) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      shadowColor: Colors.white,
      backgroundColor: Colors.white,
      foregroundColor: iconColor,
    ),
    onPressed: onPressed,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 28, color: iconColor),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color.fromRGBO(31, 177, 152, 1),
          ),
        ),
      ],
    ),
  );
}
