import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Dashboard/appSuccessful_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppartmentInfoScreen extends StatefulWidget {
  const AppartmentInfoScreen({super.key});

  @override
  State<AppartmentInfoScreen> createState() => _AppartmentInfoScreenState();
}

class _AppartmentInfoScreenState extends State<AppartmentInfoScreen> {
  final TextEditingController buildingNameController = TextEditingController();
  final TextEditingController wingController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController flatNumberController = TextEditingController();
  final TextEditingController address1Controller = TextEditingController();
  final TextEditingController address2Controller = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController alternateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController ownerAddressController = TextEditingController();

  @override
  void dispose() {
    buildingNameController.dispose();
    wingController.dispose();
    typeController.dispose();
    flatNumberController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    ownerNameController.dispose();
    mobileController.dispose();
    alternateController.dispose();
    emailController.dispose();
    ownerAddressController.dispose();
    super.dispose();
  }

  Future<void> addPropertyIdToPrefs(String propertyId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> propertyIds = prefs.getStringList('propertyIds') ?? [];

    if (!propertyIds.contains(propertyId)) {
      propertyIds.add(propertyId);
      await prefs.setStringList('propertyIds', propertyIds);
    }
  }

  bool _isSaving = false;
  bool flatAdded = false;

  Future<bool> addFlatToBackend(String propertyId, String flatNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      log("[addFlatToBackend] No token found");
      return false;
    }

    final url = Uri.parse(
      'https://pct-backend-production-c6ed.up.railway.app/api/appartment/add-flat',
    );

    try {
      final bodyData = {"propertyId": propertyId, "flatNumber": flatNumber};

      log("[addFlatToBackend] Sending data: $bodyData");

      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode(bodyData),
      );

      log("[addFlatToBackend] Status: ${response.statusCode}");
      log("[addFlatToBackend] Body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse["success"] == true;
      }
    } catch (e) {
      log("[addFlatToBackend] Error: $e");
    }

    return false;
  }

  /// Save property to backend and return saved property object (or null)
  Future<Map<String, dynamic>?> savePropertyToBackend(
    Map<String, dynamic> propertyData,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      log("No token found in SharedPreferences");
      return null;
    }

    final url = Uri.parse(
      'https://pct-backend-production-c6ed.up.railway.app/api/property/add',
    );

    try {
      log("Sending property data to backend: $propertyData");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
        body: jsonEncode(propertyData),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        return responseBody['data'];
      } else {
        return null;
      }
    } catch (e) {
      log("Error saving property: $e");
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    checkToken();
  }

  void checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      log("Token not found on AppartmentInfoScreen");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Please login again")));
        Navigator.pop(context);
      }
    } else {
      log("Token available: $token");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color:const Color.fromRGBO(31, 177, 152, 1),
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
                                      (context) =>
                                          AddPropertyScreen(),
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
                          'APARTMENT',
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
            Container(
              padding: const EdgeInsets.all(30),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'FLAT DETAILS'),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Building Name',
                      controller: buildingNameController,
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Wing',
                            controller: wingController,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Type of Flat',
                            controller: typeController,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Flat Number',
                            controller: flatNumberController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    CustomTextField(
                      label: 'Address Line 1',
                      controller: address1Controller,
                    ),
                    const SizedBox(height: 17),
                    CustomTextField(
                      label: 'Address Line 2',
                      controller: address2Controller,
                    ),
                    const SizedBox(height: 25),
                    const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: SectionHeader(title: 'OWNER DETAILS'),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Owner Name',
                      controller: ownerNameController,
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Mobile Number',
                            controller: mobileController,
                          ),
                        ),
                        const SizedBox(width: 60),
                        Expanded(
                          child: CustomTextField(
                            label: 'Alternate Number',
                            controller: alternateController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    CustomTextField(label: 'Email Id', controller: emailController),
                    const SizedBox(height: 17),
                    CustomTextField(
                      label: 'Address',
                      controller: ownerAddressController,
                    ),
                    const SizedBox(height: 50),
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
                        onPressed: () async {
                          setState(() => _isSaving = true);
            
                          final brokerId = await UserPreferences.getUserId();
            
                          if (brokerId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "User not logged in, please login again",
                                ),
                              ),
                            );
                            setState(() => _isSaving = false);
                            return;
                          }
            
                          Map<String, dynamic> appartmentData = {
                            //'id': brokerId,
                            'id' : null,
                            'name': buildingNameController.text,
                            'propertyType': 'Appartment',
                            'propertyAddress1': address1Controller.text,
                            'propertyAddress2': address2Controller.text,
                            'ownerName': ownerNameController.text,
                            'email': emailController.text,
                            'mobileNumber': mobileController.text,
                            'altMoNo': alternateController.text,
                            'ownerAddress': ownerAddressController.text,
                            'details': [
                              {
                                'wing': wingController.text,
                                'flatNumber': flatNumberController.text,
                                'flatType': typeController.text,
                              },
                            ],
                          };
            
                          final savedProperty = await savePropertyToBackend(appartmentData);
            
                          setState(() => _isSaving = false);
            
                          if (savedProperty != null) {
                            final prefs = await SharedPreferences.getInstance();
                            prefs.setString('propertyId', savedProperty['_id']);
            
                            await addPropertyIdToPrefs(savedProperty['_id']);
                            if (flatAdded) {
                              log("[SAVE] Flat added successfully to backend");
                            } else {
                              log("[SAVE] Failed to add flat separately");
                            }
            
                            // ---- Normalize backend response to match UI ----
                            final normalizedData = <String, String>{
                              'id': savedProperty['_id']?.toString() ?? '',
                              'name': savedProperty['name']?.toString() ?? '',
                              'address':
                                  '${savedProperty['propertyAddress1'] ?? ''} ${savedProperty['propertyAddress2'] ?? ''}',
                              'ownerName':
                                  savedProperty['ownerName']?.toString() ?? '',
                              'email': savedProperty['email']?.toString() ?? '',
                              'mobile':
                                  savedProperty['mobileNumber']?.toString() ?? '',
                              'alternateMobile':
                                  savedProperty['altMoNo']?.toString() ?? '',
                              'ownerAddress':
                                  savedProperty['ownerAddress']?.toString() ?? '',
                              'wing': '',
                              'flatNumber': '',
                              'flatType': '',
                            };
            
                            if (savedProperty['details'] != null &&
                                savedProperty['details'] is List &&
                                savedProperty['details'].isNotEmpty) {
                              final detail = savedProperty['details'][0];
                              normalizedData['wing'] =
                                  detail['wing']?.toString() ?? '';
                              normalizedData['flatNumber'] =
                                  detail['flatNumber']?.toString() ?? '';
                              normalizedData['flatType'] =
                                  detail['flatType']?.toString() ?? '';
                            } 
            
                            final propertyId = savedProperty['_id']?.toString() ?? '';
                            
                            // ---- Navigate to success ----
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => AppartmentSuccessScreen(
                                      appartmentData: normalizedData,
                                      propertyId: propertyId,
                                    ),
                              ),
                            );
            
                            if (result != null) {
                              Navigator.pop(context, normalizedData);
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Failed to save property"),
                              ),
                            );
                          }
                        },
            
                        child:
                            _isSaving
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Text(
                                  'SAVE',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color.fromRGBO(18, 94, 81, 1),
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
