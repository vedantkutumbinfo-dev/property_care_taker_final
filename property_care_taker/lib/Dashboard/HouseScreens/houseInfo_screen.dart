import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/HouseScreens/houseSuccessful_screen.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseInfoScreen extends StatefulWidget {
  const HouseInfoScreen({super.key});

  @override
  State<HouseInfoScreen> createState() => _HouseInfoScreenState();
}

class _HouseInfoScreenState extends State<HouseInfoScreen> {
  final TextEditingController buildingNameController = TextEditingController();
  final TextEditingController wingController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController houseController = TextEditingController();
  final TextEditingController address1Controller = TextEditingController();
  final TextEditingController address2Controller = TextEditingController();
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController alternateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController ownerAddressController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    buildingNameController.dispose();
    wingController.dispose();
    typeController.dispose();
    houseController.dispose();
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
      log("Property ID saved locally: $propertyId");
    }
  }

  Future<Map<String, dynamic>?> saveHouseToBackend(
    Map<String, dynamic> houseData,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please login again")));
      return null;
    }

    final url = Uri.parse(ApiConstants.addHouse);

    try {
      log("Sending house data: $houseData");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
        body: jsonEncode(houseData),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        return responseBody['data'];
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.statusCode}")),
        );
        return null;
      }
    } catch (e) {
      log("Error saving house: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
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
      log("Token not found on houseInfoScreen");
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Please login again")));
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
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddPropertyScreen(),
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
                        const Text(
                          'HOUSE',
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'HOUSE DETAILS'),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'House Name',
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
                            label: 'House Number',
                            controller: houseController,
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
                    CustomTextField(
                      label: 'Email Id',
                      controller: emailController,
                    ),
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
                            log("User ID not found in SharedPreferences");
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
                          Map<String, dynamic> houseData = {
                            'name': buildingNameController.text,
                            'propertyType': 'House',
                            'houseAddress1': address1Controller.text,
                            'houseAddress2': address2Controller.text,
                            "brokerId": brokerId,
                            'ownerName': ownerNameController.text,
                            'email': emailController.text,
                            'mobileNumber': mobileController.text,
                            'altMoNo': alternateController.text,
                            'ownerAddress': ownerAddressController.text,
                            'flats': [
                              {
                                'wing': wingController.text,
                                'flatNumber': houseController.text,
                                'flatType': typeController.text,
                              },
                            ],
                          };

                          final savedProperty = await saveHouseToBackend(
                            houseData,
                          );

                          if (savedProperty != null) {
                            final prefs = await SharedPreferences.getInstance();
                            prefs.setString('propertyId', savedProperty['_id']);
                            await addPropertyIdToPrefs(savedProperty['_id']);

                            log(
                              "Property saved with ID: ${savedProperty['_id']}",
                            );

                            // Normalize for Success Screen
                            final normalizedData = <String, String>{
                              'id': savedProperty['_id']?.toString() ?? '',
                              'name': savedProperty['name']?.toString() ?? '',
                              'address':
                                  '${savedProperty['propertyAddress1'] ?? ''} ${savedProperty['propertyAddress2'] ?? ''}',
                            };

                            if (savedProperty['flats'] != null &&
                                savedProperty['flats'] is List &&
                                savedProperty['flats'].isNotEmpty) {
                              final detail = savedProperty['flats'][0];
                              if (detail['flats'] != null &&
                                  detail['flats'].isNotEmpty) {
                                final flat = detail['flats'][0];
                                normalizedData.addAll({
                                  'wing': detail['wing']?.toString() ?? '',
                                  'flatNumber':
                                      flat['flatNumber']?.toString() ?? '',
                                  'flatType':
                                      flat['flatType']?.toString() ?? '',
                                  'ownerName':
                                      flat['ownerName']?.toString() ?? '',
                                  'email': flat['email']?.toString() ?? '',
                                  'mobile':
                                      flat['mobileNumber']?.toString() ?? '',
                                  'alternateMobile':
                                      flat['altMoNo']?.toString() ?? '',
                                  'ownerAddress':
                                      flat['ownerAddress']?.toString() ?? '',
                                });
                              }
                            }

                            final propertyId =
                                savedProperty['_id']?.toString() ?? '';

                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => HouseSuccessScreen(
                                      houseData: normalizedData,
                                      propertyId: propertyId,
                                    ),
                              ),
                            );

                            if (result != null) {
                              Navigator.pop(context, normalizedData);
                            }
                          } else {
                            log("Failed to save property");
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
