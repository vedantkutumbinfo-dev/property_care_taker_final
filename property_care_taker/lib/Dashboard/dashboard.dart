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
            padding: const EdgeInsets.all(30),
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
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.black),
                        minimumSize: const Size(
                          120,
                          40,
                        ), // <-- set width & height
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 1,
                        ), // inner spacing
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(onPressed:() => null,
                           icon: Image.asset("assets/images/arrowleft.png")),
                          const SizedBox(width: 5),
                          const Text("Dec 21"),
                          const SizedBox(width: 5),
                          IconButton(onPressed:() => null,
                           icon: Image.asset("assets/images/arrowright.png")),
                        ],
                      ),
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
          const SizedBox(height: 20),
          // Container(
          //   padding: const EdgeInsets.symmetric(vertical: 16),
          //   decoration: const BoxDecoration(color: Colors.white),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          //     children: [
          //       _quickService(Icons.qr_code, "Share QR", () {}, Color.fromRGBO(31, 177, 152, 1)),
          //       _quickService(Icons.add_business, "+ Property", () {
          //         Navigator.push(
          //           context,
          //           MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
          //         );
          //       }, Color.fromRGBO(31, 177, 152, 1)),
          //       _quickService(Icons.person_add_alt, "+Tenant", () {}, Color.fromRGBO(31, 177, 152, 1)),
          //     ],
          //   ),
          // ),
          Center(
            child: Stack(
              children: [
                // Main box
                Container(
                  width: MediaQuery.of(context).size.width * 0.95,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: const Color.fromRGBO(31, 177, 152, 1),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: Image.asset("assets/images/qrcode.png"),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Share QR",
                              style: TextStyle(
                                color: Color.fromRGBO(83, 83, 83, 1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddPropertyScreen(),
                            ),
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: Image.asset(
                                "assets/images/properties.png",
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "+ Property",
                              style: TextStyle(
                                color: Color.fromRGBO(83, 83, 83, 1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: Image.asset("assets/images/Tenant.png"),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "+ Tenant",
                              style: TextStyle(
                                color: Color.fromRGBO(83, 83, 83, 1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                

                // Quick Services label floating on top border
                Container(
                  // height: 431,
                  // width: 732,
                  
                  child: Positioned(
                    left: 0,
                    right: 0,
                    top: -5,
                    child: Center(
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: const Text(
                          "Quick Services",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color.fromRGBO(
                              18,
                              94,
                              81,
                              1,
                            ), //rgba(18, 94, 81, 1)
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
