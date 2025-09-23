import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenentSuccess_screen.dart';

class TenantDocumentsScreen extends StatefulWidget {
  final String tenantId;
  final String tenantName;
  const TenantDocumentsScreen({super.key, required this.tenantId, required this.tenantName});

  @override
  State<TenantDocumentsScreen> createState() => _TenantDocumentsScreenState();
}

class _TenantDocumentsScreenState extends State<TenantDocumentsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _joiningDate = TextEditingController();
  final TextEditingController _leavingDate = TextEditingController();
  final TextEditingController _rentPaymentDate = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  Widget _buildTextField(String hint, {bool expand = false}) {
    final textField = TextField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00A187)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00A187)),
        ),
      ),
    );
    return expand ? Expanded(child: textField) : textField;
  }

  Widget _buildDateField(String hint, TextEditingController controller) {
    return Expanded(
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: () => _pickDate(controller),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14),
          suffixIcon: Image.asset("assets/images/calenderIcon.png"),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF00A187)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF00A187)),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadField(String hint) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 14),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF00A187)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF00A187)),
                ),
              ),
            ),
          ),
          //const SizedBox(width: 8),
          Image.asset("assets/images/uploadIcon.png",)  
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar
            Container(
              color:const Color.fromRGBO(31, 177, 152, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddTenantScreen(propertyId: '', flatData: {},),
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
                  Text(
                    "Documents for ${widget.tenantName}",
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

            // Tabs
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF1FB198),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFF1FB198),
                tabs: const [
                  Tab(text: "Flat Details"),
                  Tab(text: "Tenant Details"),
                  Tab(text: "Documents"),
                ],
              ),
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // First Tab - Just Text
                  const Center(
                    child: Text(
                      "Flat Details Information Here",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  // Second Tab - Just Text
                  const Center(
                    child: Text(
                      "Tenant Details Information Here",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  // Third Tab - All Details Form
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "OTHER DETAILS",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildTextField("Monthly Rent (Amount in rupees)"),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildDateField("Joining date", _joiningDate),
                            const SizedBox(width: 16),
                            _buildDateField("Leaving date", _leavingDate),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildDateField("Rent Payment Date", _rentPaymentDate),
                            const SizedBox(width: 16),
                            _buildTextField("Security Deposit", expand: true),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "DOCUMENT DETAILS",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildTextField("Aadhar Number"),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildUploadField("Identity Proof"),
                            const SizedBox(width: 16),
                            _buildUploadField("Address Proof"),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildUploadField("Rent Agreement"),
                            const SizedBox(width: 16),
                            _buildUploadField("Tenant Image"),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B2B40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TenentSuccessScreen(),
                          ),
                        );
                            },
                            child: const Text(
                              "SAVE",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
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
