import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppartmentAddFlatScreen extends StatefulWidget {
  final String propertyId;
  final String propertyName;
  final List<Map<String, dynamic>> existingFlats;

  const AppartmentAddFlatScreen({
    super.key,
    required this.propertyId,
    required this.propertyName,
     required this.existingFlats,
  });

  @override
  State<AppartmentAddFlatScreen> createState() =>
      _AppartmentAddFlatScreenState();
}

class _AppartmentAddFlatScreenState extends State<AppartmentAddFlatScreen> {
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

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    fetchPropertyDetails();
  }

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

  Future<void> fetchPropertyDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) return;

    final response = await http.get(
      Uri.parse("${ApiConstants.fetchPropertyById}?id=${widget.propertyId}"),
      headers: {
        "Content-Type": "application/json",
        'Authorization': 'Bearer $token',
        'x-access-token': token,
      },
    );

    if (response.statusCode == 200) {
      final propertyData = jsonDecode(response.body)['data'];

      setState(() {
        buildingNameController.text = propertyData['name'] ?? "";
        address1Controller.text = propertyData['propertyAddress1'] ?? "";
        address2Controller.text = propertyData['propertyAddress2'] ?? "";
      });

      log("Property prefilled: ${propertyData.toString()}");
    } else {
      log("Failed to fetch property: ${response.body}");
    }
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

  Future<void> addFlatToBackend() async {
    final newFlatNumber = flatNumberController.text.trim();
final newWing = wingController.text.trim();

bool alreadyExists = widget.existingFlats.any((flat) =>
    flat["flatNumber"].toString() == newFlatNumber &&
    flat["wing"].toString() == newWing);

if (alreadyExists) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Flat number already exists in this wing"),
      backgroundColor: Colors.red,
    ),
  );
  setState(() => _isSaving = false);
  return;
}
    setState(() => _isSaving = true);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session expired. Login again")),
      );
      setState(() => _isSaving = false);
      return;
    }

    Map<String, dynamic> flatData = {
      "appartmentId": widget.propertyId,
      "wing": wingController.text.trim(),
      "flatNumber": flatNumberController.text.trim(),
      "flatType": typeController.text.trim(),
      "ownerName": ownerNameController.text.trim(),
      "email": emailController.text.trim(),
      "mobileNumber": mobileController.text.trim(),
      "altMoNo": alternateController.text.trim(),
      "ownerAddress": ownerAddressController.text.trim(),
    };

    log("Sending flat data: ${jsonEncode(flatData)}");

    final response = await http.put(
      Uri.parse(ApiConstants.propertyAddNewFlat),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'x-access-token': token,
      },
      body: jsonEncode(flatData),
    );

    log("Status: ${response.statusCode}");
    log("Body: ${response.body}");

    setState(() => _isSaving = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Flat added successfully")));

      Navigator.pop(context, true); // return true to refresh previous screen
    } else {
      final message = jsonDecode(response.body)['message'] ?? "Flat add failed";
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<bool> editApartmentFlatBackend(
    String flatId,
    String newFlatNumber,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) return false;

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.editApartmentFlat),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
          "Content-Type": "application/json",
        },
        body: jsonEncode({"flatId": flatId, "flatNumber": newFlatNumber}),
      );

      log("EDIT FLAT STATUS => ${response.statusCode}");
      log("EDIT FLAT BODY => ${response.body}");

      return response.statusCode == 200 &&
          jsonDecode(response.body)["success"] == true;
    } catch (e) {
      log("Edit flat error: $e");
      return false;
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
                        Text(
                          widget.propertyName,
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
                    const SectionHeader(title: 'OWNER DETAILS'),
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
                      label: 'Owner Address',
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
                          await addFlatToBackend();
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
                                  'ADD',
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
