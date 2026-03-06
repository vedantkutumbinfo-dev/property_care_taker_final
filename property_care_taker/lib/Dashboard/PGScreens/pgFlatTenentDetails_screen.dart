import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGScreens/addTenent_screen.dart';
//import 'package:property_care_taker/Dashboard/ApartmentScreens/flatDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';

class PGFlatTenentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> flatData;
  final String propertyId;
  final String flatId;
  final String flatNumber;
  final String pgName;
  

  const PGFlatTenentDetailsScreen({
    super.key,
    required this.flatData,
    required this.propertyId,
    required this.flatId,
    required this.flatNumber,
    required this.pgName,
    
  });

  @override
  State<PGFlatTenentDetailsScreen> createState() =>
      _PGFlatTenentDetailsScreenState();
}

class _PGFlatTenentDetailsScreenState extends State<PGFlatTenentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    assert(widget.propertyId.isNotEmpty, "❌ propertyId is empty");
    assert(widget.pgName.isNotEmpty, "❌ pgName is empty");
    assert(widget.flatId.isNotEmpty, "❌ flatId is empty");

    _tabController = TabController(length: 2, vsync: this);
  }

  /// ---------- COMMON ROW ----------
  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ),
          const Text(":", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- SECTION HEADER ----------
  Widget sectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1FB198),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    log("PGFlatTenentDetailsScreen DATA 👉 ${widget.flatData}");

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// ---------- HEADER ----------
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "PG | ${widget.flatNumber} | ${widget.flatData['roomNumber']} | ${widget.flatData['bedNumber']}",
                  ),
                ],
              ),
            ),

            /// ---------- TABS ----------
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1FB198),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1FB198),
              tabs: const [
                Tab(text: "Details"),
                
                Tab(text: "Ledger"),
              ],
            ),

            /// ---------- TAB CONTENT ----------
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  /// ================= DETAILS TAB =================
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 12),

                        /// ADD TENANT BUTTON
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2F3E5C),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => AddTenantPGScreen(
                                      flatData: widget.flatData,
                                      pgId: '', // ✅ CORRECT
                                    ),
                              ),
                            );
                          },

                          child: const Text(
                            "ADD TENANT",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// ---------- PG DETAILS ----------
                        sectionHeader("PG Details"),
                        detailRow("Name", widget.pgName),
                        detailRow("Wing", widget.flatData['wing'] ?? ''),
                        detailRow(
                          "Type of Flat",
                          widget.flatData['flatType'] ?? '',
                        ),
                        detailRow("Flat Number", widget.flatNumber),
                        detailRow("Room Number", widget.flatData['roomNumber']),
                        detailRow("Bed Number", widget.flatData['bedNumber']),

                        detailRow(
                          "Address",
                          widget.flatData['pgAddress1'] ?? '',
                        ),

                        const SizedBox(height: 16),

                        /// ---------- OWNER DETAILS ----------
                        sectionHeader("Owner Details"),
                        detailRow("Name", widget.flatData['ownerName'] ?? ''),
                        detailRow(
                          "Mobile Number",
                          widget.flatData['mobile'] ?? '',
                        ),
                        detailRow(
                          "Alternate Number",
                          widget.flatData['alternateMobile'] ?? '',
                        ),
                        detailRow("Email Id", widget.flatData['email'] ?? ''),
                        detailRow(
                          "Address",
                          widget.flatData['ownerAddress'] ?? '',
                        ),

                        const SizedBox(height: 30),

                        /// Decorative image
                        Image.asset(
                          'assets/images/addProperty.png',
                          height: 220,
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                  ),

                  

                  /// ================= LEDGER =================
                  const Center(child: Text("Ledger")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
