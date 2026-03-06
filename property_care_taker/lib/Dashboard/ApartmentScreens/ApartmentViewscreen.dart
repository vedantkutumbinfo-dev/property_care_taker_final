import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/history_screen.dart';

class ApartmentFlatDetailsViewScreen extends StatelessWidget {
  final Map<String, dynamic> flatData;

  const ApartmentFlatDetailsViewScreen({super.key, required this.flatData});

  Widget buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(":"),
          const SizedBox(width: 16),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      flatData["propertyName"] ?? "Flat Details",
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 TAB BAR
              Container(
                color: Colors.white,
                child: const TabBar(
                  labelColor: Color(0xFF00A187),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Color(0xFF00A187),
                  indicatorWeight: 3,
                  tabs: [
                    Tab(text: "Apartment Details"),
                    Tab(text: "Tenant History"),
                  ],
                ),
              ),

              // 🔹 TAB VIEW
              Expanded(
                child: TabBarView(
                  children: [
                    // FIRST TAB (Your Current UI)
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 12),

                          // FLAT DETAILS
                          Container(
                            width: double.infinity,
                            color: const Color(0xFF1FB198),
                            padding: const EdgeInsets.only(
                              left: 30,
                              top: 6,
                              bottom: 6,
                            ),
                            child: const Text(
                              "Flat Details",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          buildRow("Wing", flatData["wing"] ?? ""),
                          buildRow("Flat Number", flatData["flatNumber"] ?? ""),
                          buildRow("Flat Type", flatData["flatType"] ?? ""),
                          buildRow(
                            "Monthly Rent",
                            flatData["monthlyRent"]?.toString() ?? "Not Set",
                          ),

                          const SizedBox(height: 12),

                          // OWNER DETAILS
                          Container(
                            width: double.infinity,
                            color: const Color(0xFF1FB198),
                            padding: const EdgeInsets.only(
                              left: 30,
                              top: 6,
                              bottom: 6,
                            ),
                            child: const Text(
                              "Owner Details",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          buildRow("Owner Name", flatData["ownerName"] ?? ""),
                          buildRow("Mobile", flatData["mobile"] ?? ""),
                          buildRow(
                            "Alternate Mobile",
                            flatData["alternateMobile"] ?? "",
                          ),
                          buildRow("Email", flatData["email"] ?? ""),
                          buildRow("Address", flatData["ownerAddress"] ?? ""),
                        ],
                      ),
                    ),

                    // SECOND TAB (Tenant History)
                    HistoryScreen(
                      flatId: flatData["flatId"] ?? "",
                      flatData: flatData,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
