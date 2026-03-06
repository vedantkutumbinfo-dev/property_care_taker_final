import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/addTenantOtherDetails.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';

class AddTenantPGScreen extends StatefulWidget {
  final Map<String, dynamic> flatData;
  final String pgId;

  const AddTenantPGScreen({
    super.key,
    required this.flatData,
    required this.pgId,
  });

  @override
  State<AddTenantPGScreen> createState() => _AddTenantPGScreenState();
}

class _AddTenantPGScreenState extends State<AddTenantPGScreen> {
  /// ---------------- Controllers ----------------
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController altMobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  /// ---------------- Save Tenant ----------------
  Future<void> _saveTenant() async {
    try {
      final token = await UserPreferences.getToken();
      if (token == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      final payload = {
        "name": nameController.text.trim(),
        "mobileNumber": mobileController.text.trim(),
        "altMobileNumber": altMobileController.text.trim(),
        "email": emailController.text.trim(),
        "address1": addressController.text.trim(),
      };

      log("ADD TENANT PAYLOAD 👉 $payload");

      final response = await http.post(
        Uri.parse(ApiConstants.addTenant),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode(payload),
      );

      log("STATUS  ${response.statusCode}");
      log("RESPONSE  ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final tenantId = data["data"]["_id"];

        debugPrint("PG ID VALUE  ${widget.pgId}");

        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => AddTenantOtherDetailsPGScreen(
                  tenantId: tenantId,
                  tenantName: nameController.text,
                  pgId: widget.flatData["pgId"],

                 flatData: widget.flatData,

                ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Failed to save tenant")),
        );
      }
    } catch (e, st) {
      log("ERROR 👉 $e", stackTrace: st);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  /// ---------------- Detail Row ----------------
  Widget buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
      child: Row(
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
          const Text(":", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Text(
              value ?? '',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- Input Field ----------------
  Widget inputField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("ADD TENANT PG DATA 👉 ${widget.flatData}");

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            /// Bottom Image
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 250,
                fit: BoxFit.cover,
              ),
            ),

            /// Foreground Content
            SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Header
                  Container(
                    color: const Color(0xFF00A187),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          "ADD TENANT",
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

                  /// PG Label
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        "PG",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1FB198),
                        ),
                      ),
                    ),
                  ),

                  /// Flat Details
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "FLAT DETAILS",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  buildDetailRow("Name", widget.flatData['pgName']),
                  buildDetailRow("Wing", widget.flatData['wing']),
                  buildDetailRow("Type of Flat", widget.flatData['flatType']),
                  buildDetailRow("Flat Number", widget.flatData['flatNumber']),
                  buildDetailRow("Room Number", widget.flatData['roomNumber']),
                  buildDetailRow("Bed Number", widget.flatData['bedNumber']),
                  buildDetailRow("Address", widget.flatData['pgAddress1']),

                  const SizedBox(height: 24),

                  /// Tenant Details
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "TENANT DETAILS",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: inputField("Tenant Name", nameController),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      children: [
                        Expanded(
                          child: inputField("Mobile Number", mobileController),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: inputField(
                            "Alternate Number",
                            altMobileController,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: inputField("Email Id", emailController),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: inputField("Address", addressController),
                  ),

                  const SizedBox(height: 30),

                  /// Save Button
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F3E5C),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 4,
                      ),
                      onPressed: _saveTenant,
                      child: const Text(
                        "SAVE & NEXT",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
