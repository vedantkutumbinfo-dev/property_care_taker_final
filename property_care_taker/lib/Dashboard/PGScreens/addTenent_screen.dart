import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PGRoomDisplay_screen.dart';

class PGTenentDetailsScreen extends StatefulWidget {
  const PGTenentDetailsScreen({super.key});

  @override
  State<PGTenentDetailsScreen> createState() =>
      _PGTenentDetailsScreenState();
}

class _PGTenentDetailsScreenState extends State<PGTenentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Widget buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label text (left-aligned)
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

          // Colon aligned at fixed position
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),

          // Value (flexible width)
          Expanded(
            flex: 5,
            child: Text(
              value ?? '',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            /// Bottom decorative image
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 470,
                fit: BoxFit.cover,
              ),
            ),

            /// Foreground content
            Column(
              children: [
                // Custom green header with back arrow and title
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
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>PGRoomDetailsScreen()
                                              
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.arrow_back, 
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            // Title (centered)
                            const Text(
                              'PG  |  F104  |  R1  |  B1',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                ),

                // Tab bar
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF1FB198),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF1FB198),
                    tabs: const [
                      Tab(text: "Details"),
                      Tab(text: "Tenant History"),
                      Tab(text: "Ledger"),
                    ],
                  ),
                ),

                // Tab content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Apartment Details Tab
                      SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const SizedBox(height: 20),
                            Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2F3E5C),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 4,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                  (context) => AddTenantScreen(propertyId: '', flatData: {},),
                                  ),
                                  );
                                 },
                                child: const Text(
                                  "ADD TENENT",
                                  style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: 430,
                              color: Color.fromRGBO(31, 177, 152, 1),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 30),
                                child: const Text(
                                  "PG Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            buildDetailRow("Name", 'name'),
                            buildDetailRow("Wing", 'wing'),
                            buildDetailRow("Type of Flat", 'flatType'),
                            buildDetailRow("Flat Number", 'flatNumber'),
                            buildDetailRow("Room Number", 'roomNumber'),
                            buildDetailRow("Bed Number", 'bedNumber'),
                            buildDetailRow("Address", 'address'),

                            const SizedBox(height: 20),

                            Container(
                              width: 430,
                              color: Color.fromRGBO(31, 177, 152, 1),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 30),
                                child: const Text(
                                  "Owner Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),

                            buildDetailRow("Name", 'ownerName'),
                            buildDetailRow("Mobile Number", 'mobile'),
                            buildDetailRow(
                              "Alternate Number",
                              'alternateMobile',
                            ),
                            buildDetailRow("Email Id", 'email'),
                            buildDetailRow("Address", 'ownerAddress'),

                            const SizedBox(height: 30),
                          ],
                        ),
                      ),

                      // Tenant History Tab
                      const Center(child: Text("Tenant History Data")),

                      // Ledger Tab
                      const Center(child: Text("Ledger Data")),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // Bottom navigation bar
      //bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }
}