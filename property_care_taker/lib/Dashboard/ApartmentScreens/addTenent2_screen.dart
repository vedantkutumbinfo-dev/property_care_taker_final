import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenentSuccess_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class TenantDocumentsScreen extends StatefulWidget {
  final String tenantId;
  final String tenantName;
  final String propertyId; // pass the property id
  final Map<String, dynamic> flatData;
  const TenantDocumentsScreen({
    super.key,
    required this.tenantId,
    required this.tenantName,
    required this.propertyId,
    required this.flatData,
  });

  @override
  State<TenantDocumentsScreen> createState() => _TenantDocumentsScreenState();
}

class _TenantDocumentsScreenState extends State<TenantDocumentsScreen>
    with SingleTickerProviderStateMixin {
  DateTimeRange? _rentDateRange;
  late TabController _tabController;

  // Class-level controllers
  final TextEditingController _joiningDate = TextEditingController();
  final TextEditingController _monthlyRent = TextEditingController();
  final TextEditingController _securityDeposit = TextEditingController();
  final TextEditingController _aadharNumber = TextEditingController();

  final TextEditingController _identityProofController =
      TextEditingController();
  final TextEditingController _addressProofController = TextEditingController();
  final TextEditingController _rentAgreementController =
      TextEditingController();
  final TextEditingController _tenantImageController = TextEditingController();

  // Store picked file paths
  String? identityProofPath;
  String? addressProofPath;
  String? rentAgreementPath;
  String? tenantImagePath;

 bool _validateOtherDetails() {
  if (_monthlyRent.text.trim().isEmpty ||
      _joiningDate.text.trim().isEmpty ||
      _rentDateRange == null ||
      _securityDeposit.text.trim().isEmpty ||
      _aadharNumber.text.trim().isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please fill all the details completely"),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );

    return false;
  }

  return true;
}

  @override
  void initState() {
    super.initState();
    log("TenantDocumentsScreen initialized for tenantId: ${widget.tenantId}");
    log("🔥 Received flatData in TenantDocumentsScreen:");
    log(widget.flatData.toString());
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);

    _checkToken();
  }

  Future<void> _pickRentDateRangeSimple() async {
    final DateTime? start = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (start == null) return;

    final DateTime? end = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: start,
      lastDate: DateTime(2100),
    );

    if (end == null) return;

    setState(() {
      _rentDateRange = DateTimeRange(start: start, end: end);
    });
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    log("Token available at TenantDocumentsScreen: $token");
  }

  Future<void> _pickDate(
    TextEditingController controller,
    String fieldName,
  ) async {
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

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    bool expand = false,
  }) {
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
    String hint,
    TextEditingController controller,
    void Function(String) onPicked,
  ) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap:
                  () => _pickFileOrCamera(
                    hint,
                    controller,
                    onPicked,
                  ), // ✅ tap on textfield
              child: AbsorbPointer(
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
            ),
          ),
          GestureDetector(
            onTap:
                () => _pickFileOrCamera(
                  hint,
                  controller,
                  onPicked,
                ), // ✅ icon tap also works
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
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null || token.isEmpty) {
        log("Token is null or empty. Redirecting to login...");
        return;
      }

      // New helper to encode a file as base64 string with prefix, or empty string if no file
      Future<String> encodeFileBase64(String? path) async {
        if (path == null) return "";
        final file = File(path);
        if (!await file.exists()) return "";
        final bytes = await file.readAsBytes();

        // Determine mime type based on extension
        String mimeType = "image/jpeg"; // default fallback
        final ext = path.split('.').last.toLowerCase();
        if (ext == 'png') {
          mimeType = 'image/png';
        } else if (ext == 'jpg' || ext == 'jpeg')
          mimeType = 'image/jpeg';
        else if (ext == 'pdf')
          mimeType = 'application/pdf';
        // Add other mime types if needed

        final base64Str = base64Encode(bytes);
        return "data:$mimeType;base64,$base64Str";
      }

      String? convertDateToIso(String dateStr) {
        if (dateStr.isEmpty) return null;
        try {
          final parts = dateStr.split('/');
          if (parts.length != 3) return null;
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          final date = DateTime(year, month, day);
          return date.toIso8601String().split('T').first; // returns yyyy-MM-dd
        } catch (_) {
          return null;
        }
      }

      // Build request body with base64 encoded files or empty string
      Map<String, dynamic> requestBody = {
        "id": widget.tenantId,
        "propertyId": widget.propertyId,
        "monthlyRent": _monthlyRent.text,
        "joiningDate": convertDateToIso(_joiningDate.text) ?? "",
        "securityDeposite": _securityDeposit.text,
        "startRentPayDate":
            _rentDateRange != null
                ? _rentDateRange!.start.toIso8601String().split('T').first
                : "",

        "endRentPayDate":
            _rentDateRange != null
                ? _rentDateRange!.end.toIso8601String().split('T').first
                : "",
        "aadhaarNumber": _aadharNumber.text,
        "identityProof": await encodeFileBase64(identityProofPath),
        "addressProof": await encodeFileBase64(addressProofPath),
        "rentAgreement": await encodeFileBase64(rentAgreementPath),
        "profileImage": await encodeFileBase64(tenantImagePath),
      };

      log("Sending Payload: ${jsonEncode(requestBody)}");

      final url = Uri.parse(ApiConstants.tenantDocs);
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-access-token': token,
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        log("Tenant updated successfully");

        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => TenentSuccessScreen(
                  propertyId: widget.propertyId,
                  tenantId: widget.tenantId,
                  tenantName: widget.tenantName,
                  flatData: widget.flatData, // pass it
                ),
          ),
        );
      } else {
        log("Failed to update tenant: ${response.statusCode}");
        log("Server message: ${response.body}");
      }

      log("======== SAVE TENANT DOCUMENTS END ========");
    } catch (e) {
      log("Error saving tenant: $e");
    }
  }

  Future<void> _pickFileOrCamera(
    String hint,
    TextEditingController controller,
    void Function(String) onPicked,
  ) async {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text("Camera"),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (image != null) {
                    controller.text = image.path;
                    onPicked(image.path);
                    log("Camera image picked for $hint: ${image.path}");
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Gallery / Files"),
                onTap: () async {
                  Navigator.pop(context);
                  FilePickerResult? result = await FilePicker.platform
                      .pickFiles(type: FileType.any);
                  if (result != null) {
                    final path = result.files.single.path!;
                    controller.text = path;
                    onPicked(path);
                    log("File picked for $hint: $path");
                  }
                },
              ),
            ],
          ),
        );
      },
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
                        _buildTextField(
                          _monthlyRent,
                          "Monthly Rent (Amount in rupees)",
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildDateField("Joining date", _joiningDate),
                          ],
                        ),

                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                readOnly: true,
                                onTap: _pickRentDateRangeSimple,
                                decoration: const InputDecoration(
                                  hintText: "Rent Payment Range",
                                  suffixIcon: Icon(Icons.calendar_month),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Color(0xFF00A187),
                                    ),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Color(0xFF00A187),
                                    ),
                                  ),
                                ),
                                controller: TextEditingController(
                                  text:
                                      _rentDateRange == null
                                          ? ""
                                          : "${_rentDateRange!.start.day}/${_rentDateRange!.start.month}/${_rentDateRange!.start.year} - "
                                              "${_rentDateRange!.end.day}/${_rentDateRange!.end.month}/${_rentDateRange!.end.year}",
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            _buildTextField(
                              _securityDeposit,
                              "Security Deposite",
                              expand: true,
                            ),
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
                            _buildUploadField(
                              "Identity Proof",
                              _identityProofController,
                              (path) => identityProofPath = path,
                            ),
                            const SizedBox(width: 16),
                            _buildUploadField(
                              "Address Proof",
                              _addressProofController,
                              (path) => addressProofPath = path,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildUploadField(
                              "Rent Agreement",
                              _rentAgreementController,
                              (path) => rentAgreementPath = path,
                            ),
                            const SizedBox(width: 16),
                            _buildUploadField(
                              "Tenant Image",
                              _tenantImageController,
                              (path) => tenantImagePath = path,
                            ),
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
                              if (_validateOtherDetails()) {
                                _saveTenantDocuments();
                              }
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
