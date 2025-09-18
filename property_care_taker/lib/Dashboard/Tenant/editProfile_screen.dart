import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:property_care_taker/Utils/sharedPreferences.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  String gender = "Male";
  File? _profileImage;
  bool _isLoading = false; // 🔹 Loader flag

  String? tenantId;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _altMobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTenantId();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _altMobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _loadTenantId() async {
    final userData = await UserPreferences.getUserData();
    if (userData['id'] != null) {
      setState(() {
        tenantId = userData['id'];
        _nameController.text = userData['name'] ?? '';
        _mobileController.text = userData['mobileNumber'] ?? '';
        _emailController.text = userData['email'] ?? '';
      });
      log("Loaded tenant profile data: $userData");
    } else {
      log("No tenant data found in SharedPreferences!");
    }
  }

  Future<void> _editTenant() async {
    log("Starting tenant edit API call...");

    if (tenantId == null) {
      log("Tenant ID is null. Cannot update profile.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Tenant ID not found")),
      );
      return;
    }

    try {
      log("Preparing request...");
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse(
          "https://pct-backend-production-3ff6.up.railway.app/api/tenent/edit-profile",
        ),
      );

      // Step 2: Add fields
      log("Adding fields...");
      request.fields['id'] = tenantId!;
      request.fields['name'] = _nameController.text.trim();
      request.fields['gender'] = gender;
      request.fields['mobileNumber'] = _mobileController.text.trim();
      request.fields['alternateMobile'] = _altMobileController.text.trim();
      request.fields['email'] = _emailController.text.trim();

      log("Fields: ${request.fields}");

      // Step 3: Add image (if exists)
      if (_profileImage != null) {
        log("Adding profile image: ${_profileImage!.path}");
        request.files.add(
          await http.MultipartFile.fromPath(
            'profileImage',
            _profileImage!.path,
          ),
        );
      } else {
        log("No profile image selected.");
      }

      // Step 4: Send request
      log("Sending request to backend...");
      setState(() => _isLoading = true);
      var response = await request.send();
      setState(() => _isLoading = false);

      // Step 5: Get response
      var responseBody = await response.stream.bytesToString();
      log("Raw response body: $responseBody");

      if (response.statusCode == 200) {
        var data = json.decode(responseBody);
        log("Tenant updated successfully: $data");

        // 🔹 Update SharedPreferences with new data
        await UserPreferences.saveUserData(
          token: (await UserPreferences.getToken()) ?? '',
          userId: tenantId!,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          mobileNumber: _mobileController.text.trim(),
        );
        log("SharedPreferences updated with new profile data.");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!")),
        );
        Navigator.pop(context);
      } else {
        log("Failed with status: ${response.statusCode}");
        log("Error response: $responseBody");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      log("Exception occurred: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    log("Tenant edit API call finished.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  // 🔹 Green header
                  Container(
                    height: 60,
                    color: const Color(0xFF1FB198),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              "PROFILE",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🔹 Page content
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Profile picture (click to change)
                        GestureDetector(
                          onTap: _pickImage,
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundImage: _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : const AssetImage(
                                            "assets/images/profilePic.png",
                                          )
                                        as ImageProvider,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Add picture",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Section Title
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "EDIT PROFILE",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color.fromRGBO(18, 94, 81, 1),
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Name field
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: "Name",
                            labelStyle: TextStyle(fontWeight: FontWeight.w600),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1FB198)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF1FB198),
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Gender selection
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Gender",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Row(
                          children: [
                            Radio<String>(
                              value: "Male",
                              groupValue: gender,
                              activeColor: const Color(0xFF1FB198),
                              onChanged: (value) {
                                setState(() => gender = value!);
                              },
                            ),
                            const Text("Male"),
                            const SizedBox(width: 20),
                            Radio<String>(
                              value: "Female",
                              groupValue: gender,
                              activeColor: const Color(0xFF1FB198),
                              onChanged: (value) {
                                setState(() => gender = value!);
                              },
                            ),
                            const Text("Female"),
                            const SizedBox(width: 20),
                            Radio<String>(
                              value: "Others",
                              groupValue: gender,
                              activeColor: const Color(0xFF1FB198),
                              onChanged: (value) {
                                setState(() => gender = value!);
                              },
                            ),
                            const Text("Others"),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Mobile Number
                        TextField(
                          controller: _mobileController,
                          decoration: const InputDecoration(
                            labelText: "Mobile Number",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1FB198)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF1FB198),
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),

                        // Alternate Mobile Number
                        TextField(
                          controller: _altMobileController,
                          decoration: const InputDecoration(
                            labelText: "Alternate Mobile Number",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1FB198)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF1FB198),
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),

                        // Email Id
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: "Email Id",
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1FB198)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF1FB198),
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 30),

                        // Save button
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromRGBO(31, 177, 152, 0.7),
                                Color.fromRGBO(31, 177, 152, 1),
                                Color.fromRGBO(31, 177, 152, 0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ElevatedButton(
                            onPressed: _editTenant,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "SAVE",
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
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

            // 🔹 Loader overlay
            if (_isLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
