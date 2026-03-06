import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/BankScreens/fetchAcc_screen.dart';
import 'package:property_care_taker/Dashboard/qrViewScreen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'dart:convert';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  File? _image;
  String? backendImageUrl;
  Map<String, dynamic>? settlementBankAccount;

  bool isEditing = false;
  String? selectedGender;

  final businessNameController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final altMobileController = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final officeAddressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchProfileFromBackend();
    loadUserData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    nameController.dispose();
    mobileController.dispose();
    altMobileController.dispose();
    emailController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    super.dispose();
  }

  Future<void> fetchProfileFromBackend() async {
    final userData = await UserPreferences.getUserData();
    final token = userData['token'];
    final brokerId = userData['userId'];

    if (token == null || brokerId == null) return;

    final url = Uri.parse(
      "${ApiConstants.baseUrl}/broker/profile?id=$brokerId",
    );

    print("Fetching profile from backend...");

    final response = await http.get(
      url,
      headers: {"Content-Type": "application/json", "x-access-token": token},
    );

    print("Fetch STATUS: ${response.statusCode}");
    print("Fetch BODY: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final brokerData = decoded['data'];

      setState(() {
        nameController.text = brokerData['name'] ?? '';
        emailController.text = brokerData['email'] ?? '';
        mobileController.text = brokerData['mobileNumber'] ?? '';
        altMobileController.text = brokerData['altMoNo'] ?? '';
        address1Controller.text = brokerData['address1'] ?? '';
        address2Controller.text = brokerData['address2'] ?? '';
        businessNameController.text = brokerData['businessName'] ?? '';
        officeAddressController.text = brokerData['officeAddress'] ?? '';
        selectedGender = brokerData['gender'] ?? "Male";
      });

      // Update local cache
      await UserPreferences.saveUserData(
        userId: brokerId,
        token: token,
        name: brokerData['name'] ?? '',
        email: brokerData['email'] ?? '',
        mobileNumber: brokerData['mobileNumber'] ?? '',
        altMoNo: brokerData['altMoNo'],
        address1: brokerData['address1'],
        address2: brokerData['address2'],
        businessName: brokerData['businessName'],
        officeAddress: brokerData['officeAddress'],
        gender: brokerData['gender'],
      );
      setState(() {
        backendImageUrl = brokerData['profileImage'];
        print("📸 Backend Image URL: $backendImageUrl");
      });
    }
  }

  Future<void> loadUserData() async {
    final userData = await UserPreferences.getUserData();

    print("USER DATA FROM PREFS: $userData"); // ✅ ADD THIS

    setState(() {
      nameController.text = userData['name'] ?? '';
      emailController.text = userData['email'] ?? '';
      mobileController.text = userData['mobileNumber'] ?? '';
      altMobileController.text = userData['altMoNo'] ?? '';
      address1Controller.text = userData['address1'] ?? '';
      address2Controller.text = userData['address2'] ?? '';
      businessNameController.text = userData['businessName'] ?? '';
      officeAddressController.text = userData['officeAddress'] ?? '';
    });
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        final imagePath = pickedFile.path;

        setState(() {
          _image = File(imagePath);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  static Future<void> saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImage', path);
  }

  static Future<String?> getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('profileImage');
  }

  Future<void> _updateProfile() async {
    final url = ApiConstants.brokerEditProfile;

    final userData = await UserPreferences.getUserData();
    final token = userData['token'];
    final brokerId = userData['userId'];

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No token found. Please login again')),
      );
      return;
    }

    String? base64Image;

    // ✅ Convert image to base64 if selected
    if (_image != null) {
      List<int> imageBytes = await _image!.readAsBytes();
      String rawBase64 = base64Encode(imageBytes);

      // Add MIME type prefix (VERY IMPORTANT)
      base64Image = "data:image/jpeg;base64,$rawBase64";

      print("📤 Sending image with prefix");
      print("📤 IMAGE SELECTED");
      print("Image path: ${_image!.path}");
      print("Base64 length: ${base64Image.length}");
    } else {
      print("⚠️ No image selected");
    }

    final Map<String, dynamic> bodyData = {
      "id": brokerId,
      "name": nameController.text,
      "mobileNumber": mobileController.text,
      "altMoNo": altMobileController.text,
      "email": emailController.text,
      "address1": address1Controller.text,
      "address2": address2Controller.text,
      "gender": selectedGender,
      "businessName": businessNameController.text,
      "officeAddress": officeAddressController.text,
    };

    // ✅ Add image only if exists
    if (base64Image != null) {
      bodyData["profileImage"] = base64Image;
    }
    print("📤 SENDING DATA TO BACKEND:");

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', 'x-access-token': token},
        body: jsonEncode(bodyData),
      );
      print("📥 RESPONSE STATUS: ${response.statusCode}");
      print("📥 RESPONSE BODY: ${response.body}");

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.body)));
      }
    } catch (e) {
      print("ERROR: $e");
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
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Title (centered)
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            'PROFILE',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // EDIT/SAVE button (aligned right)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              if (isEditing) {
                                await _updateProfile();
                              }
                              setState(() {
                                isEditing = !isEditing;
                              });
                            },
                            child: Text(
                              isEditing ? 'SAVE' : 'EDIT',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ),

            const SizedBox(height: 10),
            Center(child: _profileImage()),
            const SizedBox(height: 16),
            TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF1FB198),
              labelColor: const Color(0xFF1FB198),
              unselectedLabelColor: Colors.black54,
              tabs: const [
                Tab(text: 'Personal Details'),
                Tab(text: 'Business Details'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildPersonalDetails(), _buildBusinessDetails()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileImage() {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey[300],
          backgroundImage:
              backendImageUrl != null && backendImageUrl!.isNotEmpty
                  ? NetworkImage("${ApiConstants.serverUrl}$backendImageUrl")
                  : const AssetImage('assets/images/profilePicDemo.png')
                      as ImageProvider,
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: isEditing ? _pickImage : null,
            child: Image.asset("assets/images/profileCamera.png"),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalDetails() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildEditableField('Name', nameController),
          const SizedBox(height: 8),
          _buildGenderSelector(),
          const SizedBox(height: 8),
          _buildEditableField('Mobile Number', mobileController),
          const SizedBox(height: 8),
          _buildEditableField('Alternate Mobile Number', altMobileController),
          const SizedBox(height: 8),
          _buildEditableField('Email Id', emailController),
          const SizedBox(height: 8),
          _buildEditableField('Address Line 1', address1Controller),
          const SizedBox(height: 8),
          _buildEditableField('Address Line 2', address2Controller),
        ],
      ),
    );
  }

  Widget _buildBusinessDetails() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 1. Business Name
          _buildEditableField('Business Name', businessNameController),

          // 2. Name (tenant sees when they make payment)
          _buildEditableField('Name', nameController),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(right: 79),
            child: const Text('Your Tenant see this when they make Payment'),
          ),
          const SizedBox(height: 8),

          // 3. View QR (navigates further)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'View QR',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: const Text(
              'View, download or share your All In One payment QR',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.black54,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShareQrPage()),
              );
            },
          ),
          //const Divider(color: Color.fromRGBO(31, 177, 152, 1),),
          const Divider(),

          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Settlement Bank Account',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            subtitle: Row(
              children: [
                Expanded(
                  child: Text(
                    settlementBankAccount != null
                        ? "${settlementBankAccount!['bankName']} "
                            "(****${settlementBankAccount!['accountNumber'].toString().substring(settlementBankAccount!['accountNumber'].length - 4)})"
                        : "No account selected",
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    final selectedAccount = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettlementBankAccountScreen(),
                      ),
                    );
                    if (selectedAccount != null && mounted) {
                      setState(() {
                        settlementBankAccount = selectedAccount;
                      });
                    }
                  },
                  child: const Text(
                    'EDIT',
                    style: TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          //const Divider(color: Color.fromRGBO(31, 177, 152, 1),),
          const Divider(),

          // 5. Office Address
          _buildEditableField(
            'Office Address (Optional)',
            officeAddressController,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        TextField(
          controller: controller,
          enabled: isEditing,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1FB198)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1FB198)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gender'),
        Row(
          children: [
            _buildRadio('Male'),
            _buildRadio('Female'),
            _buildRadio('Others'),
          ],
        ),
      ],
    );
  }

  Widget _buildRadio(String label) {
    return Row(
      children: [
        Radio<String>(
          value: label,
          groupValue: selectedGender,
          onChanged:
              isEditing
                  ? (val) {
                    setState(() {
                      selectedGender = val!;
                    });
                  }
                  : null,
        ),
        Text(label),
      ],
    );
  }
}
