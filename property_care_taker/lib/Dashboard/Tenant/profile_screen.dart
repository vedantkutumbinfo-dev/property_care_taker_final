import 'dart:io';
import 'dart:convert';
import 'dart:developer';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/Tenant/editProfile_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';

class TenantProfileScreen extends StatefulWidget {
  const TenantProfileScreen({super.key, required this.tenantId});
  final String tenantId;

  @override
  State<TenantProfileScreen> createState() => _TenantProfileScreenState();
}

class _TenantProfileScreenState extends State<TenantProfileScreen> {
  int _selectedIndex = 0;
  bool isLoading = false;
  File? _pickedImage;
  String? profileImageUrl;

  String? tenantName;
  String? tenantEmail;
  String? tenantMobile;
  

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Map<String, dynamic>? tenantData;

  @override
  void initState() {
    super.initState();
    _loadTenantData();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return; // user cancelled
    setState(() => _pickedImage = File(pickedFile.path));

    final bytes = await _pickedImage!.readAsBytes();
    final base64Image = base64Encode(bytes);
    final token = await UserPreferences.getToken();

    try {
      final response = await http.post(
        Uri.parse(
          "https://pct-backend-production-e752.up.railway.app/api/broker/tenent-docs",
        ), // same route that calls editTenent
        headers: {
          'Content-Type': 'application/json',
          'x-access-token': token ?? '',
        },
        body: jsonEncode({
          "id": widget.tenantId,
          "profileImage": "data:image/png;base64,$base64Image",
        }),
      );

      log("Profile image upload response: ${response.body}");
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          profileImageUrl = data['data']['profileImage'];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile picture updated successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: ${data['message']}")),
        );
      }
    } catch (e) {
      log("Error uploading profile image: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error uploading image: $e")));
    }
  }

  Future<void> _loadTenantData() async {
    setState(() => isLoading = true);
    final token = await UserPreferences.getToken();

    try {
      final tenantDataFromApi = await fetchTenantProfile(
        widget.tenantId,
        token ?? '',
      );
      setState(() {
        profileImageUrl = tenantDataFromApi['profileImage'];
        tenantData = tenantDataFromApi;
        tenantName = tenantDataFromApi['name'];
        tenantEmail = tenantDataFromApi['email'];
        tenantMobile = tenantDataFromApi['mobileNumber'];
      });
    } catch (e) {
      log("Error fetching tenant profile: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<Map<String, dynamic>> fetchTenantProfile(
    String tenantId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse(
        "https://pct-backend-production-e752.up.railway.app/api/tenent/profile?id=$tenantId",
      ),
      headers: {
        "Content-Type": "application/json", 
        "x-access-token": token},
    );

    log("Tenant profile raw response: ${response.body}"); // only log body

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      final tenant = responseData['data'] ?? {};
      await UserPreferences.saveUserData(
        userId: tenant['_id'] ?? tenantId,
        token: token,
        name: tenant['name'] ?? '',
        email: tenant['email'] ?? '',
        mobileNumber: tenant['mobileNumber'] ?? '',
      );
      return tenant;
    } else {
      throw Exception(
        responseData['message'] ?? 'Failed to fetch tenant profile',
      );
    }
  }

  Widget _buildNavItem(String darkIcon, String lightIcon, int index) {
    bool isSelected = _selectedIndex == index;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: Image.asset(
              isSelected ? darkIcon : lightIcon,
              height: 60, // ⬅️ increased size
              width: 60, // ⬅️ increased size
            ),
          ),
        ),
        Icon(
          Icons.arrow_drop_up,
          size: 30,
          color: isSelected ? Colors.black : Colors.transparent,
        ),
        const SizedBox(height: 2),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Top Bar
            Container(
              color: const Color(0xFF1FB198),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),

                  const Spacer(),

                  const SizedBox(width: 24),

                  const Text(
                    "PROFILE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),

                  const Spacer(),

                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () async{
                      if (tenantData == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Tenant data not loaded yet!"),
                          ),
                        );
                        return;
                      }
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => EditProfilePage(
                                tenantData: tenantData!,
                                tenantId: widget.tenantId,
                              ),
                        ),
                      );
                      if (result == true) {
                        // When EditProfilePage pops with success, reload the data
                        await _loadTenantData();
                      }
                    },
                    child: const Text(
                      "EDIT",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),



                  const SizedBox(width: 20),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Profile Picture with Camera
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundImage:
                      _pickedImage != null
                          ? FileImage(_pickedImage!)
                          : (profileImageUrl != null &&
                                      profileImageUrl!.isNotEmpty
                                  ? NetworkImage(
                                    "https://pct-backend-production-e752.up.railway.app${profileImageUrl!}",
                                  )
                                  : const AssetImage(
                                    'assets/images/profilePic.png',
                                  ))
                              as ImageProvider,
                ),
                GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: Image.asset(
                      "assets/images/profileCamera.png",
                      height: 30,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Text(
              tenantName ?? tenantData?['tenantName'] ?? "Tenant",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),

            const SizedBox(height: 25),

            // Heading above Profile Details
            Padding(
              padding: const EdgeInsets.only(right: 305),
              child: const Text(
                "PROFILE ",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(81, 94, 81, 1), //rgba(18, 94, 81, 1)
                ),
              ),
            ),

            const SizedBox(height: 12),

            //Profile Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child:
                  tenantData == null
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                        children: [
                          ProfileRow(
                            label: "Name",
                            value: tenantName ?? tenantData?['name'] ?? '-',
                          ),
                          ProfileRow(
                            label: "Mobile Number",
                            value:
                                tenantMobile ??
                                tenantData?['mobileNumber'] ??
                                '-',
                          ),
                          ProfileRow(
                            label: "Alternate Number",
                            value:
                                tenantData?['altMobileNumber'] ??
                                '-', // only if exists in backend
                          ),
                          ProfileRow(
                            label: "Email Id",
                            value: tenantEmail ?? tenantData?['email'] ?? '-',
                          ),
                        ],
                      ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Image.asset(
                'assets/images/tenantProfileIcon.png',
                height: 350,
                width: 400,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: Container(
        height: 70,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => _onItemTapped(0),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/informationIconDark.png',
                  'assets/images/informationIcon.png',
                  0,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(1),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/ledgerIconDark.png',
                  'assets/images/ledgerIcon.png',
                  1,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _onItemTapped(2),
              child: SizedBox(
                width: 100,
                child: _buildNavItem(
                  'assets/images/helpIconDark.png',
                  'assets/images/helpIcon.png',
                  2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileRow extends StatelessWidget {
  final String label;
  final String value;
  const ProfileRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 130, // ✅ match spacing from SS
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          const Text(":", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
