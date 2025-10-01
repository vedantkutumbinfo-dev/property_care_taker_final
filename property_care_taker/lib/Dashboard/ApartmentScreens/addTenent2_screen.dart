import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenentSuccess_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TenantDocumentsScreen extends StatefulWidget {
  final String tenantId;
  final String tenantName;
  final String propertyId; // pass the property id

  const TenantDocumentsScreen({
    super.key,
    required this.tenantId,
    required this.tenantName,
    required this.propertyId,
  });

  @override
  State<TenantDocumentsScreen> createState() => _TenantDocumentsScreenState();
}

class _TenantDocumentsScreenState extends State<TenantDocumentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Class-level controllers
  final TextEditingController _joiningDate = TextEditingController();
  final TextEditingController _leavingDate = TextEditingController();
  final TextEditingController _rentPaymentDate = TextEditingController();
  final TextEditingController _monthlyRent = TextEditingController();
  final TextEditingController _securityDeposit = TextEditingController();
  final TextEditingController _aadharNumber = TextEditingController();

  final TextEditingController _identityProofController = TextEditingController();
  final TextEditingController _addressProofController = TextEditingController();
  final TextEditingController _rentAgreementController = TextEditingController();
  final TextEditingController _tenantImageController = TextEditingController();

  // Store picked file paths
  String? identityProofPath;
  String? addressProofPath;
  String? rentAgreementPath;
  String? tenantImagePath;

  @override
  void initState() {
    super.initState();
    log("TenantDocumentsScreen initialized for tenantId: ${widget.tenantId}");
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);

     _checkToken();
  }

  Future<void> _checkToken() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("token");
  log("Token available at TenantDocumentsScreen: $token");
}

  Future<void> _pickDate(TextEditingController controller, String fieldName) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = "${picked.day}/${picked.month}/${picked.year}";
      log("$fieldName picked: ${controller.text}");
    }
  }

  Widget _buildTextField(TextEditingController controller, String hint,
      {bool expand = false}) {
    final textField = TextField(
      controller: controller,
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
        onTap: () => _pickDate(controller, hint),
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

  Widget _buildUploadField(
      String hint, TextEditingController controller, void Function(String) onPicked) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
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
          GestureDetector(
            onTap: () async {
              log("Picking file for $hint");
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.any,
              );
              if (result != null) {
                String filePath = result.files.single.path!;
                controller.text = filePath;
                onPicked(filePath);
                log("Picked file for $hint: $filePath");
              }
            },
            child: Image.asset(
              "assets/images/uploadIcon.png",
              width: 30,
              height: 30,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTenantDocuments() async {
  try {
    log("======== SAVE TENANT DOCUMENTS START ========");

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null || token.isEmpty) {
      log("Token is null or empty. Redirecting to login...");
      return;
    }

    log("Token used in API call: $token");

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://pct-backend-production-e752.up.railway.app/api/tenent/edit-profile'),
    );

    // ✅ Use x-access-token header
    request.headers.addAll({
      'x-access-token': token,
      // Optional: keep Authorization too if backend allows
      'Authorization': 'Bearer $token',
    });

    // Add text fields
    request.fields['id'] = widget.tenantId;
    request.fields['propertyId'] = widget.propertyId;
    request.fields['monthlyRent'] = _monthlyRent.text;
    request.fields['securityDeposit'] = _securityDeposit.text;
    request.fields['joiningDate'] = _joiningDate.text;
    request.fields['leavingDate'] = _leavingDate.text;
    request.fields['rentPaymentDate'] = _rentPaymentDate.text;
    request.fields['aadharNumber'] = _aadharNumber.text;

    // Log all fields being sent
    log("Request Fields:");
    request.fields.forEach((key, value) {
      log("$key = $value");
    });

    // Add files if selected
    if (identityProofPath != null) {
      log("Adding Identity Proof: $identityProofPath");
      request.files.add(await http.MultipartFile.fromPath('identityProof', identityProofPath!));
    }
    if (addressProofPath != null) {
      log("Adding Address Proof: $addressProofPath");
      request.files.add(await http.MultipartFile.fromPath('addressProof', addressProofPath!));
    }
    if (rentAgreementPath != null) {
      log("Adding Rent Agreement: $rentAgreementPath");
      request.files.add(await http.MultipartFile.fromPath('rentAgreement', rentAgreementPath!));
    }
    if (tenantImagePath != null) {
      log("Adding Tenant Image: $tenantImagePath");
      request.files.add(await http.MultipartFile.fromPath('profileImage', tenantImagePath!));
    }

    log("======== SENDING REQUEST TO BACKEND ========");

    // Send request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    log("Response Status: ${response.statusCode}");
    log("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      log("Tenant updated successfully");
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TenentSuccessScreen(
            tenantId: widget.tenantId,
            tenantName: widget.tenantName,
          ),
        ),
      );
    } else {
      log("Failed to update tenant: ${response.statusCode}");
    }

    log("======== SAVE TENANT DOCUMENTS END ========");
  } catch (e) {
    log("Error saving tenant: $e");
  }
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
              color: const Color.fromRGBO(31, 177, 152, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    widget.tenantName,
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
                  const Center(child: Text("Flat Details Information Here")),
                  const Center(child: Text("Tenant Details Information Here")),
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
                        _buildTextField(_monthlyRent, "Monthly Rent (Amount in rupees)"),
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
                            _buildTextField(_securityDeposit, "Security Deposit",
                                expand: true),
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
                        _buildTextField(_aadharNumber, "Aadhar Number"),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildUploadField("Identity Proof", _identityProofController,
                                (path) => identityProofPath = path),
                            const SizedBox(width: 16),
                            _buildUploadField("Address Proof", _addressProofController,
                                (path) => addressProofPath = path),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildUploadField("Rent Agreement", _rentAgreementController,
                                (path) => rentAgreementPath = path),
                            const SizedBox(width: 16),
                            _buildUploadField("Tenant Image", _tenantImageController,
                                (path) => tenantImagePath = path),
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
                            onPressed: _saveTenantDocuments,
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
