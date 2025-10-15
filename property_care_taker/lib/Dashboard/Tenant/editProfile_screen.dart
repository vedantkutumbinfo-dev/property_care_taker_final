import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';

class EditProfilePage extends StatefulWidget {
  final String tenantId;
  final Map<String, dynamic>? tenantData;

  const EditProfilePage({
    super.key,
    required this.tenantId,
    this.tenantData,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  String gender = "Male";
  bool isLoading = false;
  File? _profileImage;
  String? profileImageUrl;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _altMobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTenantData();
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
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<Map<String, dynamic>> fetchTenantProfile(String tenantId, String token) async {
    final response = await http.get(
         Uri.parse("${ApiConstants.tenantProfile}?id=$tenantId"),
      headers: {
        "Content-Type": "application/json", 
        "x-access-token": token},
    );

    log("Tenant profile raw response: ${response.body}");
    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      final tenant = responseData['data'] ?? {};
      return tenant;
    } else {
      throw Exception(responseData['message'] ?? 'Failed to fetch tenant profile');
    }
  }

  Future<void> _loadTenantData() async {
  setState(() => isLoading = true);

  final token = await UserPreferences.getToken();
  if (token == null || widget.tenantId.isEmpty) {
    log("Token or tenantId missing");
    setState(() => isLoading = false);
    return;
  }

  try {
    // Fetch tenant data
    final tenantDataFromApi = await fetchTenantProfile(widget.tenantId, token);

    setState(() {
      final profileImage = tenantDataFromApi['profileImage'];
      
      // Construct full image URL if needed
      if (profileImage != null && profileImage.isNotEmpty) {
        profileImageUrl = profileImage.startsWith("http")
            ? profileImage
            : "${ApiConstants.baseUrl}$profileImage";
      } else {
        profileImageUrl = null;
      }

      // Populate controllers
      _nameController.text = tenantDataFromApi['name'] ?? '';
      _emailController.text = tenantDataFromApi['email'] ?? '';
      _mobileController.text = tenantDataFromApi['mobileNumber'] ?? '';
      _altMobileController.text = tenantDataFromApi['altMobileNumber'] ?? '';
      gender = tenantDataFromApi['gender'] ?? 'Male';
    });
  } catch (e) {
    log("Error fetching tenant profile: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Failed to load tenant profile: $e")),
    );
  } finally {
    setState(() => isLoading = false);
  }
}

  Future<void> _editTenant() async {
  if (widget.tenantId.isEmpty) return;

  setState(() => isLoading = true);
  final token = await UserPreferences.getToken();
  if (token == null) return;

  try {
    Map<String, dynamic> body = {
      "id": widget.tenantId,
      "userName": _nameController.text.trim(),
      "gender": gender,
      "mobileNumber": _mobileController.text.trim(),
      "altMobileNumber": _altMobileController.text.trim(),
      "email": _emailController.text.trim(),
      };

      // Always send profileImage as string
      if (_profileImage != null) {
        final bytes = await _profileImage!.readAsBytes();
        final base64Image = base64Encode(bytes);

        // Send it as a single string (backend expects this)
        body['profileImage'] = "data:image/jpeg;base64,$base64Image";
      } else {
        body['profileImage'] = ""; // send empty string if no image
      }



      final response = await http.put(
        Uri.parse(ApiConstants.tenantEditProfile),
        headers: {
        "Content-Type": "application/json",
        "x-access-token": token,
      },
      body: jsonEncode(body),
    );

    log("Status Code: ${response.statusCode}");
    log("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!")));
      Navigator.pop(context, true);
    } else {
      final data = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${data['message']}")));
    }
  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Error: $e")));
  } finally {
    setState(() => isLoading = false);
  }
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
                  // Header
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

                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundImage: _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : (profileImageUrl != null
                                        ? NetworkImage(profileImageUrl!)
                                        : const AssetImage("assets/images/profilePic.png"))
                                        as ImageProvider,
                              ),
                              const SizedBox(height: 8),
                              const Text("Add picture",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Section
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

                        _buildTextField(_nameController, "Name"),
                        _buildGenderSelector(),
                        _buildTextField(_mobileController, "Mobile Number",
                            keyboardType: TextInputType.phone),
                        _buildTextField(_altMobileController, "Alternate Mobile Number",
                            keyboardType: TextInputType.phone),
                        _buildTextField(_emailController, "Email Id",
                            keyboardType: TextInputType.emailAddress),

                        const SizedBox(height: 30),

                        ElevatedButton(
                          onPressed: _editTenant,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1FB198),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 50, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            "SAVE",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1FB198))),
          focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1FB198), width: 2)),
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: ["Male", "Female", "Others"].map((g) {
        return Row(
          children: [
            Radio<String>(
              value: g,
              groupValue: gender,
              activeColor: const Color(0xFF1FB198),
              onChanged: (value) => setState(() => gender = value!),
            ),
            Text(g),
            const SizedBox(width: 20),
          ],
        );
      }).toList(),
    );
  }
}
