import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGScreens/history_screen.dart';

class ViewBedDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> bedData;
  final String flatId;
  final String pgId;
  final String roomId;
  final Map<String, dynamic> flatData; // ✅ FULL FLAT + PG DATA

  const ViewBedDetailsScreen({
    super.key,
    required this.bedData,
    required this.flatId,
    required this.pgId,
    required this.roomId,
    required this.flatData,
  });

  /// ---------------- Row Widget ----------------
  Widget buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 16),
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

  /// ---------------- Section Title ----------------
  Widget sectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1FB198),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ---------------- Get Tenant Name ----------------
  String getTenantName(Map<String, dynamic>? tenant) {
    if (tenant == null) return "-";
    if (tenant["name"] != null) return tenant["name"].toString();
    return "-";
  }

  /// ---------------- Remove Time ----------------
  String formatDate(String? value) {
    if (value == null || value.isEmpty) return "-";
    return value.contains("T") ? value.split("T").first : value;
  }

  @override
  Widget build(BuildContext context) {
    final bookedTenant = bedData["bookedTenentId"];
    final noticeTenant = bedData["noticeTenentId"];
    final bedId = bedData["_id"]?.toString() ?? "";

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // 🔹 CUSTOM HEADER (Like House/Apartment)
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
                    const Text(
                      "Bed Details",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 TAB BAR (Below header, white background)
              const TabBar(
                labelColor: Color(0xFF00A187),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xFF00A187),
                indicatorWeight: 3,
                tabs: [Tab(text: "Details"), Tab(text: "History")],
              ),

              // 🔹 TAB VIEW
              Expanded(
                child: TabBarView(
                  children: [
                    // -------- TAB 1 : DETAILS --------
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),

                          sectionTitle("Bed Details"),

                          buildRow(
                            "Bed Number",
                            bedData["bedNumber"]?.toString() ?? "-",
                          ),

                          buildRow("Status", bedData["status"] ?? "-"),

                          buildRow(
                            "Monthly Rent",
                            bookedTenant?["monthlyRent"]?.toString() ?? "-",
                          ),

                          const SizedBox(height: 16),

                          sectionTitle("Booked Tenant"),

                          buildRow("Name", getTenantName(bookedTenant)),

                          buildRow(
                            "Leaving Date",
                            formatDate(
                              bookedTenant?["leavingDate"]?.toString(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          sectionTitle("Notice Tenant"),

                          buildRow("Name", getTenantName(noticeTenant)),

                          buildRow(
                            "Leaving Date",
                            formatDate(
                              noticeTenant?["leavingDate"]?.toString(),
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),

                    // -------- TAB 2 : HISTORY --------
                    bedId.isEmpty
                        ? const Center(child: Text("No Bed ID Found"))
                        : HistoryScreen(
                          bedId: bedId,
                          bedData: bedData,
                          pgId: pgId,
                          roomId: roomId,
                          roomNumber: int.parse(bedData["roomNumber"] ?? "0"),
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
