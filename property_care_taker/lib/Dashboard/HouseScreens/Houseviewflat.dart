import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/history_screen.dart';


class HouseFlatDetailsViewScreen extends StatelessWidget {
  final Map<String, dynamic> flatData;

  const HouseFlatDetailsViewScreen({
    super.key,
    required this.flatData,
  });

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(":"),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

 @override
Widget build(BuildContext context) {
  return DefaultTabController(
    length: 2,
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  Text(
                    flatData["houseName"] ?? "Flat Details",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // 🔹 TAB BAR
            const TabBar(
              labelColor: Color(0xFF1FB198),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF1FB198),
              tabs: [
                Tab(text: "House Details"),
                Tab(text: "History"),
              ],
            ),

            // 🔹 TAB VIEW
            Expanded(
              child: TabBarView(
                children: [

                  // ---------- TAB 1 : HOUSE DETAILS ----------
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 12),

                        // FLAT DETAILS
                        Container(
                          width: double.infinity,
                          color: const Color(0xFF1FB198),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                          child: const Text(
                            "Flat Details",
                            style: TextStyle(color: Colors.white, fontSize: 15),
                          ),
                        ),

                        buildDetailRow("House Name", flatData["houseName"] ?? ""),
                        buildDetailRow("Flat Number", flatData["flatNumber"] ?? ""),
                        buildDetailRow("Flat Type", flatData["flatType"] ?? ""),
                        buildDetailRow(
                          "Monthly Rent",
                          flatData["monthlyRent"]?.toString() ?? "-",
                        ),

                        const SizedBox(height: 12),

                        // OWNER DETAILS
                        Container(
                          width: double.infinity,
                          color: const Color(0xFF1FB198),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                          child: const Text(
                            "Owner Details",
                            style: TextStyle(color: Colors.white, fontSize: 15),
                          ),
                        ),

                        buildDetailRow("Owner Name", flatData["ownerName"] ?? ""),
                        buildDetailRow("Mobile", flatData["mobile"] ?? ""),
                        buildDetailRow("Alternate Mobile", flatData["alternateMobile"] ?? ""),
                        buildDetailRow("Email", flatData["email"] ?? ""),
                        buildDetailRow("Address", flatData["ownerAddress"] ?? ""),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // ---------- TAB 2 : HISTORY ----------
                  HistoryHouseScreen(
                    flatId: flatData["flatId"] ?? "", flatData: flatData,
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}}