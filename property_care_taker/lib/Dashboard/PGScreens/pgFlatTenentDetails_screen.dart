import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
//import 'package:property_care_taker/Dashboard/ApartmentScreens/flatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';

class PGFlatTenentDetailsScreen extends StatefulWidget {
  final String flatId;
  final String flatNumber;
  final String pgName;
  final List<Map<String, dynamic>> rooms;
  final String propertyId;
  final Map<String, dynamic> flatData;

  const PGFlatTenentDetailsScreen({
    super.key,
    required this.flatData,
    required this.propertyId,
    required this.flatId,
    required this.flatNumber,
    required this.pgName,
    required this.rooms});

  @override
  State<PGFlatTenentDetailsScreen> createState() =>
      _PGFlatTenentDetailsScreenState();
}

class _PGFlatTenentDetailsScreenState extends State<PGFlatTenentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    log("Received flatData in details screen: ${widget.flatData}");
    log("Received propertyId in details screen: ${widget.propertyId}");
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PropertyListScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TenantsListScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LedgerListScreen()),
        );
        break;
    }
  }

  // ---------- Bottom Navigation ----------
  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(4, (index) {
          final isSelected = _currentIndex == index;

          final List<String> icons = [
            'assets/images/homeIcon.png',
            'assets/images/propertiesIcon.png',
            'assets/images/tenentsIcon.png',
            'assets/images/ledgerIcon.png',
          ];

          final List<String> selectedIcons = [
            'assets/images/homeIconDark.png',
            'assets/images/propertiesIconDark.png',
            'assets/images/tenentsIconDark.png',
            'assets/images/ledgerIconDark.png',
          ];

          return GestureDetector(
            onTap: () => _onTabTapped(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isSelected ? selectedIcons[index] : icons[index],
                  width: 33,
                  height: 44,
                ),
                const SizedBox(height: 4),
                isSelected
                    ? const Icon(
                      Icons.arrow_drop_up,
                      color: Colors.black,
                      size: 20,
                    )
                    : const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget buildDetailRow(String label, String? key) {
    final value = widget.flatData[key]?.toString() ?? '';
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
          //const SizedBox(width: 40,),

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
              value,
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
                                  Navigator.pop(context);
                                },
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            // Title (centered)
                            Text(
                              widget.flatData['pgName'] ?? '',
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
                      Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                          
                            children: [
                              
                              const SizedBox(height: 13),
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
                                            (context) => AddTenantApartmentScreen( flatData:widget.flatData, propertyId: widget.propertyId, ),  // pass the flat data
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
                              const SizedBox(height: 13),
                              Container(
                                width: 430,
                                color: Color.fromRGBO(31, 177, 152, 1),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 30),
                                  child: const Text(
                                    "Flat Details",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                          
                              buildDetailRow("Name", 'pgName'),
                              buildDetailRow("Wing", 'wing'),
                              buildDetailRow("Type of Flat", 'flatType'),
                              buildDetailRow("Flat Number", 'flatNumber'),
                              buildDetailRow("Address", 'pgAddress1'),
                          
                              const SizedBox(height: 14),
                          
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
                              buildDetailRow("Alternate Number", 'alternateMobile',),
                              buildDetailRow("Email Id", 'email'),
                              buildDetailRow("Address", 'ownerAddress'),
                          
                              /// Bottom decorative image
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Image.asset(
                                  'assets/images/addProperty.png',
                                  height: 252,
                                  width: 570,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Tenant History Tab
                      Column(
                        children: [
                          const Center(child: Text("Tenant History Data")),
                          SizedBox(height: 400,),
                          /// Bottom decorative image
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Image.asset(
                              'assets/images/addProperty.png',
                              height: 262,
                              width: 570,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),

                      // --------- Tab 3: Ledger ---------
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 15),
                            Center(
                              child: Text(
                                "2021-2022",
                                style: TextStyle(
                                  fontFamily: 'Raleway',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color.fromRGBO(239, 116, 60, 1),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Table header
                            Container(
                              color: Color.fromRGBO(54, 159, 137, 1),
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 8,
                              ),
                              child: Row(
                                children: const [
                                  SizedBox(width: 20),
                                  Text(
                                    "Month",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 55),
                                  Text(
                                    "Due",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 80),
                                  Text(
                                    "Payment",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 45),
                                  Text(
                                    "Balance",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Ledger rows
                            ...[
                              {
                                "month": "March",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Feb",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Jan",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Dec",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Nov",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Oct",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Sept",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "Aug",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "July",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "June",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "May",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                              {
                                "month": "April",
                                "due": "20,000",
                                "payment": "20,000",
                                "balance": "20,000",
                              },
                            ].map((row) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                  horizontal: 30,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      row["month"]!,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color.fromRGBO(31, 177, 152, 1),
                                      ),
                                    ),
                                    Text(
                                      row["due"]!,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color.fromRGBO(133, 133, 133, 1),
                                      ),
                                    ),

                                    Text(
                                      row["payment"]!,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color.fromRGBO(133, 133, 133, 1),
                                      ),
                                    ),
                                    Text(
                                      row["balance"]!,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: Color.fromRGBO(0, 0, 0, 1),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // Bottom navigation bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }
}
