import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent2_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatTenentDetails_screen.dart';

class AddTenantScreen extends StatefulWidget {
  final String propertyId; // <-- Link tenant with property
  final Map<String, dynamic> flatData;

  const AddTenantScreen({
    super.key,
    required this.propertyId,
    required this.flatData,
  });

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();

  /// Helper for detail row
  static Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Color.fromRGBO(119, 119, 119, 1),
              ),
            ),
          ),
          const SizedBox(width: 25),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController alternateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController ownerAddressController = TextEditingController();

  Future<void> _saveTenant() async {
    final url = Uri.parse(
      "https://pct-backend-production-3ff6.up.railway.app/api/tenent/register",
    ); // <-- replace with your API endpoint

    final payload = {
      "propertyId": widget.propertyId, // <-- link tenant with property
      "name": ownerNameController.text,
      "mobileNumber": mobileController.text,
      "alternateNumber": alternateController.text,
      "email": emailController.text,
      "address": ownerAddressController.text,
      "flatId": widget.flatData["_id"] ?? "", // if available
    };

    try {
      log("📤 Sending tenant add request: $payload");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["success"] == true) {
          log("Tenant linked successfully to property ${widget.propertyId}");
          //final tenantData = data["data"];
          final tenantId = data["data"]["_id"];
          final tenantName = data["data"]["name"];

          log("✅ Tenant linked successfully with ID: $tenantId");

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => TenantDocumentsScreen(
        tenantId: tenantId,
        tenantName: tenantName,
      ),
    ),
  );
        } else {
          log("API Error: ${data["message"]}");
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: ${data["message"]}")));
        }
      } else {
        log("Server error: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server error: ${response.statusCode}")),
        );
      }
    } catch (e, st) {
      log(" Exception while saving tenant: $e", stackTrace: st);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error occurred: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    log(" Received flatData in AddTenantScreen: ${widget.flatData}");
    log(" Received propertyId in AddTenantScreen: ${widget.propertyId}");
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color: const Color.fromRGBO(31, 177, 152, 1),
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
                                      (context) => FlatTenentDetailsScreen(
                                        flatData: widget.flatData,
                                        propertyId: '',
                                      ),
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
                          'ADD TENANT',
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
            const SizedBox(height: 8),

            /// Tab Indicator (Only one active tab: House)
            Container(
              decoration: const BoxDecoration(),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          "House",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const Divider(thickness: 1.5),
                            Container(
                              width: 45,
                              height: 2,
                              color: Color.fromRGBO(31, 177, 152, 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            /// Flat Details Section
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "FLAT DETAILS",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(18, 94, 81, 1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AddTenantScreen._buildDetailRow(
                    "Property Name",
                    widget.flatData["propertyName"] ?? "N/A",
                  ),
                  AddTenantScreen._buildDetailRow(
                    "Wing",
                    widget.flatData["wing"]?.toString() ?? "N/A",
                  ),
                  AddTenantScreen._buildDetailRow(
                    "Flat Number",
                    widget.flatData["flatNumber"]?.toString() ?? "N/A",
                  ),
                  AddTenantScreen._buildDetailRow(
                    "Type of Flat",
                    widget.flatData["flatType"] ?? "N/A",
                  ),
                  AddTenantScreen._buildDetailRow(
                    "Address",
                    "${widget.flatData["propertyAddress1"] ?? ""}, ${widget.flatData["propertyAddress2"] ?? ""}",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            /// Tenant Details Section
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: const Text(
                "TENANT DETAILS",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(18, 94, 81, 1),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 26, right: 26),
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Tenant Name',
                    controller: ownerNameController,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Mobile Number',
                          controller: mobileController,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CustomTextField(
                          label: 'Alternate Number',
                          controller: alternateController,
                        ),
                      ),
                    ],
                  ),
                  CustomTextField(
                    label: 'Email Id',
                    controller: emailController,
                  ),
                  CustomTextField(
                    label: 'Address',
                    controller: ownerAddressController,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            /// Save & Next Button
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(39, 55, 77, 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: _saveTenant,
                child: const Text(
                  "SAVE & NEXT",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14, color: Colors.black54),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
        ),
      ),
    );
  }
}
