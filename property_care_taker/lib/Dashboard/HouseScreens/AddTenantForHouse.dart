import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent2_screen.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/HouseAddTenant2.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddTenantHouseScreen extends StatefulWidget {
  final String propertyId;
  final Map<String, dynamic> flatData;

  const AddTenantHouseScreen({
    super.key,
    required this.propertyId,
    required this.flatData,
  });

  @override
  State<AddTenantHouseScreen> createState() => _AddTenantHouseScreenState();
}

class _AddTenantHouseScreenState extends State<AddTenantHouseScreen> {
  final TextEditingController tenantNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController alternateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  Future<void> _saveTenant() async {
    try {
      final token = await UserPreferences.getToken();
      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Not logged in")));
        return;
      }

      /// 1️⃣ CREATE TENANT
      final createTenantRes = await http.post(
        Uri.parse(ApiConstants.addTenant),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode({
          "propertyId": widget.propertyId,
          "name": tenantNameController.text.trim(),
          "mobileNumber": mobileController.text.trim(),
          "altMobileNumber": alternateController.text.trim(),
          "email": emailController.text.trim(),
          "address1": addressController.text.trim(),
          "flatId": widget.flatData["flatId"],
        }),
      );

      log("Create Tenant Response: ${createTenantRes.body}");

      if (createTenantRes.statusCode != 200 &&
          createTenantRes.statusCode != 201) {
        _showError("Failed to create tenant");
        return;
      }

      final tenantData = jsonDecode(createTenantRes.body)["data"];
      final tenantId = tenantData["_id"];
      final tenantName = tenantData["name"];

      /// 2️⃣ LINK TENANT TO HOUSE FLAT  ✅ IMPORTANT DIFFERENCE
      final linkFlatRes = await http.put(
        Uri.parse(ApiConstants.editHouseFlat),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode({
          "appartmentId": widget.propertyId,
          "flatId": widget.flatData["flatId"],
          "bookedTenentId": tenantId,
        }),
      );

      log("Link Flat Response: ${linkFlatRes.body}");

      if (linkFlatRes.statusCode != 200) {
        _showError("Tenant created but flat not updated");
        return;
      }

      /// Save tenantId
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("tenantId", tenantId);

      log("🔥 Passing flatData from AddTenantHouseScreen:");
      log(widget.flatData.toString());

      /// 3️⃣ MOVE TO DOCUMENTS SCREEN
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => HouseDocumentScreen(
                tenantId: tenantId,
                tenantName: tenantName,
                propertyId: widget.propertyId,
                flatData: widget.flatData,
              ),
        ),
      );
    } catch (e, st) {
      log("AddTenantHouse error: $e", stackTrace: st);
      _showError("Something went wrong");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Container(
                color: const Color(0xFF1FB198),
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
                          size: 28,
                        ),
                      ),
                    ),
                    const Text(
                      "ADD TENANT (HOUSE)",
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

              const SizedBox(height: 16),

              /// FLAT DETAILS
              /// FLAT DETAILS (SAME AS APARTMENT)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "FLAT DETAILS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF125E51),
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildDetailRow("Name", widget.flatData["houseName"] ?? ""),
                   
                    _buildDetailRow(
                      "Flat Number",
                      widget.flatData["flatNumber"].toString(),
                    ),
                    _buildDetailRow(
                      "Type of Flat",
                      widget.flatData["flatType"] ?? "",
                    ),
                    _buildDetailRow(
                      "Address",
                      "${widget.flatData["houseAddress1"] ?? ""}, "
                          "${widget.flatData["houseAddress2"] ?? ""}",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// TENANT DETAILS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TENANT DETAILS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF125E51),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _textField("Tenant Name", tenantNameController),
                    _textField("Mobile Number", mobileController),
                    _textField("Alternate Number", alternateController),
                    _textField("Email", emailController),
                    _textField("Address", addressController),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// SAVE BUTTON
              Center(
                child: ElevatedButton(
                  onPressed: _saveTenant,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF27374D),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    "SAVE & NEXT",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
          ),
        ),
      ),
    );
  }
}
