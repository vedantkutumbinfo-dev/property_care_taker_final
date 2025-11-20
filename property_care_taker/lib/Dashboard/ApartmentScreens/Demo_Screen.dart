import 'package:flutter/material.dart';

class TenantDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? tenant;

  const TenantDetailsScreen({super.key, this.tenant});

  @override
  State<TenantDetailsScreen> createState() => _TenantDetailsScreenState();
}

class _TenantDetailsScreenState extends State<TenantDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<int, bool> _issueOpen = {};
  final Map<int, String> _selectedStatus = {};
  final Map<int, bool> _dropdownOpen = {};

  final List<String> _statusImages = [
    "assets/images/unpaidIcon.png",
    "assets/images/partialIcon.png",
    "assets/images/paidIcon.png",
  ];

  late Map<String, dynamic> tenantData;

  // Helper for null-safe access
  String getValue(String key) => tenantData[key]?.toString().trim().isNotEmpty == true
      ? tenantData[key].toString()
      : "-";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    tenantData = widget.tenant ?? {};

    // Provide safe defaults if fields missing
    tenantData = {
      "name": tenantData["name"] ?? "Unnamed Tenant",
      "mobile": tenantData["mobile"] ?? "-",
      "alternate": tenantData["alternate"] ?? "-",
      "email": tenantData["email"] ?? "-",
      "address": tenantData["address"] ?? "-",
      "flatName": tenantData["flatName"] ?? "-",
      "wing": tenantData["wing"] ?? "-",
      "flatType": tenantData["flatType"] ?? "-",
      "flatNumber": tenantData["flatNumber"] ?? "-",
      "flatAddress": tenantData["flatAddress"] ?? "-",
      "rent": tenantData["rent"] ?? "-",
      "joiningDate": tenantData["joiningDate"] ?? "-",
      "leavingDate": tenantData["leavingDate"] ?? "-",
      "paymentDate": tenantData["paymentDate"] ?? "-",
      "deposit": tenantData["deposit"] ?? "-",
      "aadhar": tenantData["aadhar"] ?? "-",
      "idProof": tenantData["idProof"] ?? "-",
      "addressProof": tenantData["addressProof"] ?? "-",
      "agreement": tenantData["agreement"] ?? "-",
    };

    // Initialize states safely
    for (int i = 0; i < 6; i++) {
      _selectedStatus[i] = _statusImages[0];
      _dropdownOpen[i] = false;
      _issueOpen[i] = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildSectionTitle(String title) => Container(
        width: double.infinity,
        color: const Color(0xFF1FB198),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      );

  Widget _buildDetailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 30),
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
                  color: Color(0xFF777777),
                ),
              ),
            ),
            const Text(":", style: TextStyle(fontSize: 14)),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Text(
                value.isNotEmpty ? value : "-",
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

  @override
  Widget build(BuildContext context) {
    final tenantName = getValue("name");

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ---------- AppBar ----------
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
                      child:
                          const Icon(Icons.arrow_back, size: 28, color: Colors.white),
                    ),
                  ),
                  Text(
                    tenantName,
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

            // ---------- Tabs ----------
            Material(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF1FB198),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFF1FB198),
                tabs: const [
                  Tab(text: "Tenant Details"),
                  Tab(text: "Tenant Issue"),
                  Tab(text: "Ledger"),
                ],
              ),
            ),

            // ---------- Tab Views ----------
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ========== TAB 1 ==========
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle("Tenant Details"),
                        _buildDetailRow("Name", getValue("name")),
                        _buildDetailRow("Mobile Number", getValue("mobile")),
                        _buildDetailRow("Alternate Number", getValue("alternate")),
                        _buildDetailRow("Email Id", getValue("email")),
                        _buildDetailRow("Address", getValue("address")),

                        _buildSectionTitle("Flat Details"),
                        _buildDetailRow("Name", getValue("flatName")),
                        _buildDetailRow("Wing", getValue("wing")),
                        _buildDetailRow("Type of Flat", getValue("flatType")),
                        _buildDetailRow("Flat Number", getValue("flatNumber")),
                        _buildDetailRow("Address", getValue("flatAddress")),

                        _buildSectionTitle("Other Details"),
                        _buildDetailRow("Monthly Rent", getValue("rent")),
                        _buildDetailRow("Joining Date", getValue("joiningDate")),
                        _buildDetailRow("Leaving Date", getValue("leavingDate")),
                        _buildDetailRow("Rent Payment Date", getValue("paymentDate")),
                        _buildDetailRow("Security Deposit", getValue("deposit")),

                        _buildSectionTitle("Document Details"),
                        _buildDetailRow("Aadhar Number", getValue("aadhar")),
                        _buildDetailRow("Identity Proof", getValue("idProof")),
                        _buildDetailRow("Address Proof", getValue("addressProof")),
                        _buildDetailRow("Rent Agreement", getValue("agreement")),
                      ],
                    ),
                  ),

                  // ========== TAB 2 ==========
                  ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "I have paid the rent but it’s not showing in the account. What should I do?",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _issueOpen[index] = !_issueOpen[index]!;
                                    }),
                                    child: Image.asset(
                                      _issueOpen[index]!
                                          ? "assets/images/openIcon.png"
                                          : "assets/images/closeIcon.png",
                                      height: 20,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    "21st Oct 2021",
                                    style: TextStyle(
                                      fontFamily: 'Raleway',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // ========== TAB 3 ==========
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 15),
                        const Center(
                          child: Text(
                            "2021-2022",
                            style: TextStyle(
                              fontFamily: 'Raleway',
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFEF743C),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          color: const Color(0xFF369F89),
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          child: const Row(
                            children: [
                              SizedBox(width: 20),
                              Text("Month", style: TextStyle(color: Colors.white, fontSize: 12)),
                              SizedBox(width: 55),
                              Text("Due", style: TextStyle(color: Colors.white, fontSize: 12)),
                              SizedBox(width: 60),
                              Text("Payment", style: TextStyle(color: Colors.white, fontSize: 12)),
                              SizedBox(width: 50),
                              Text("Balance", style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                        ...["Mar", "Feb", "Jan", "Dec", "Nov", "Oct"]
                            .asMap()
                            .entries
                            .map((entry) {
                          final index = entry.key;
                          final month = entry.value;
                          return Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.only(left: 30),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: Colors.grey.shade300),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      month,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF1FB198),
                                      ),
                                    ),
                                    const SizedBox(width: 58),
                                    const Text("20,000", style: TextStyle(fontSize: 12)),
                                    const SizedBox(width: 58),
                                    const Text("20,000", style: TextStyle(fontSize: 12)),
                                    const SizedBox(width: 58),
                                    const Text("20,000", style: TextStyle(fontSize: 12)),
                                    IconButton(
                                      onPressed: () => setState(() {
                                        _dropdownOpen[index] = !_dropdownOpen[index]!;
                                      }),
                                      icon: Icon(
                                        _dropdownOpen[index]!
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        size: 22,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_dropdownOpen[index]!)
                                GestureDetector(
                                  onTap: () => setState(() {
                                    final nextIndex = (_statusImages
                                                .indexOf(_selectedStatus[index]!) +
                                            1) %
                                        _statusImages.length;
                                    _selectedStatus[index] = _statusImages[nextIndex];
                                  }),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 30),
                                    child: Image.asset(
                                      _selectedStatus[index]!,
                                      height: 30,
                                      width: 30,
                                    ),
                                  ),
                                ),
                            ],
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
      ),
    );
  }
}
