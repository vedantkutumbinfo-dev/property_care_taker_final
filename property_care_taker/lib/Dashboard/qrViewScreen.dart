import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShareQrPage extends StatefulWidget {
  const ShareQrPage({super.key});

  @override
  State<ShareQrPage> createState() => _ShareQrPageState();
}

class _ShareQrPageState extends State<ShareQrPage> {
  bool isEditing = false;
  File? _qrImage;
  String? backendQrUrl;
  String? profileImageUrl;
  String? profileName;
  String _upiId = "";
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _fetchQrFromBackend();
    _loadUpi();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_upiId.isEmpty) {
        _editUpiDialog();
      }
    });
  }

  Future<void> _pickQrImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final imagePath = pickedFile.path;
      File imageFile = File(imagePath);

      // Optional: show immediately on this device
      setState(() {
        _qrImage = imageFile;
      });

      // Upload to backend
      await _uploadQrToBackend(imageFile);

      // Refresh from backend after upload
      await _fetchQrFromBackend();
    }
  }

  Future<void> _fetchQrFromBackend() async {
    final userData = await UserPreferences.getUserData();
    final token = userData['token'];
    final brokerId = userData['userId'];

    // ✅ ADD THIS NULL CHECK
    if (token == null || brokerId == null) {
      print("Token or Broker ID is null");
      return;
    }

    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/broker/profile?id=$brokerId"),
      headers: {
        'Content-Type': 'application/json',
        'x-access-token': token, // now safe
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'];
      setState(() {
        backendQrUrl = data['qrCode'];
        _upiId = data['upiId'] ?? "";
        profileImageUrl = data['profileImage'];
        profileName = data['name'];
      });

      print("📸 Backend QR URL: $backendQrUrl");
      print("📸 Profile Image URL: $profileImageUrl");
      print("👤 Profile Name: $profileName");
    }
  }

  Future<void> _saveUpiToBackend(String upiId) async {
    final userData = await UserPreferences.getUserData();
    final token = userData['token'];
    final brokerId = userData['userId'];

    if (token == null || brokerId == null) {
      print("Token or Broker ID is null");
      return;
    }

    final body = {"id": brokerId, "upiId": upiId};

    final response = await http.put(
      Uri.parse(ApiConstants.brokerEditProfile),
      headers: {'Content-Type': 'application/json', 'x-access-token': token},
      body: jsonEncode(body),
    );

    print("UPI Save Status: ${response.statusCode}");
    print("UPI Save Body: ${response.body}");

    if (response.statusCode == 200) {
      setState(() {
        _upiId = upiId;
      });
    }
  }

  Future<void> _uploadQrToBackend(File imageFile) async {
    final userData = await UserPreferences.getUserData();
    final token = userData['token'];
    final brokerId = userData['userId'];

    if (token == null) return;

    List<int> imageBytes = await imageFile.readAsBytes();
    String rawBase64 = base64Encode(imageBytes);

    String base64Image = "data:image/jpeg;base64,$rawBase64";

    if (brokerId == null) {
      print("Broker ID is null");
      return;
    }

    final Map<String, dynamic> body = {"id": brokerId, "qrCode": base64Image};

    final response = await http.put(
      Uri.parse(ApiConstants.brokerEditProfile),
      headers: {'Content-Type': 'application/json', 'x-access-token': token},
      body: jsonEncode(body),
    );

    print("QR Upload Status: ${response.statusCode}");
    print("QR Upload Body: ${response.body}");
  }

  Future<void> _loadUpi() async {
    final savedUpi = await UserPreferences.getUpiId();

    if (savedUpi != null && savedUpi.isNotEmpty) {
      setState(() {
        _upiId = savedUpi;
      });
    }
  }

  void _editUpiDialog() {
    final controller = TextEditingController(text: _upiId);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add / Edit UPI ID"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Enter UPI ID (example@bank)",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final newUpi = controller.text.trim();

                if (newUpi.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("UPI ID cannot be empty")),
                  );
                  return;
                }

                await _saveUpiToBackend(newUpi);

                setState(() {
                  _upiId = newUpi;
                });

                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: SingleChildScrollView(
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
                              'SHARE QR',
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
                                await _pickQrImage();
                              },

                              child: Text(
                                isEditing ? '' : 'Upload QR',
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
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Main card
                    Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      margin: const EdgeInsets.only(top: 50),
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: const Color.fromRGBO(31, 177, 152, 1),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            height: 40,
                          ), // space for avatar overlap

                          Text(
                            profileName ?? "No Name",
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // UPI ID row
                          Column(
                            children: [
                              Text(
                                _upiId.isNotEmpty
                                    ? "UPI ID: $_upiId"
                                    : "No UPI ID Added",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 6),

                              GestureDetector(
                                onTap: () async {
                                  if (_upiId.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("No UPI ID to copy"),
                                      ),
                                    );
                                    return;
                                  }

                                  await Clipboard.setData(
                                    ClipboardData(text: _upiId),
                                  );

                                  setState(() {
                                    _copied = true;
                                  });

                                  Future.delayed(
                                    const Duration(seconds: 2),
                                    () {
                                      if (mounted) {
                                        setState(() {
                                          _copied = false;
                                        });
                                      }
                                    },
                                  );
                                },
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder:
                                      (child, animation) => FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                  child:
                                      _copied
                                          ? const Text(
                                            "Copied ✔",
                                            key: ValueKey("copied"),
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          )
                                          : const Text(
                                            "Copy",
                                            key: ValueKey("copy"),
                                            style: TextStyle(
                                              color: Color.fromRGBO(
                                                31,
                                                177,
                                                152,
                                                1,
                                              ),
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          const SizedBox(height: 20),

                          // QR Image
                          SizedBox(
                            width: 180,
                            height: 180,
                            child:
                                backendQrUrl != null
                                    ? Image.network(
                                      "http://65.2.125.221:3000$backendQrUrl",
                                      fit: BoxFit.contain,
                                    )
                                    : Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color.fromRGBO(
                                            31,
                                            177,
                                            152,
                                            1,
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        "No QR Uploaded",
                                        style: TextStyle(
                                          color: Colors.black54,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                          ),

                          const SizedBox(height: 12),
                          const Text(
                            "Payments made to this QR through Paytm, GPay, PhonePe, or any other UPI app\n"
                            "will be received in your linked bank account (Paytm Payments bank - 2975).",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Share QR button
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color.fromRGBO(31, 177, 152, 1),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () async {
                              if (backendQrUrl == null ||
                                  backendQrUrl!.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Please upload QR first"),
                                  ),
                                );
                                return;
                              }

                              final fullUrl =
                                  "http://65.2.125.221:3000$backendQrUrl";

                              try {
                                // 1️⃣ Download image from server
                                final response = await http.get(
                                  Uri.parse(fullUrl),
                                );

                                if (response.statusCode == 200) {
                                  // 2️⃣ Save to temporary file
                                  final tempDir =
                                      await Directory.systemTemp.createTemp();
                                  final file = File(
                                    '${tempDir.path}/qr_image.jpg',
                                  );
                                  await file.writeAsBytes(response.bodyBytes);

                                  // 3️⃣ Share the actual image
                                  await Share.shareXFiles(
                                    [XFile(file.path)],
                                    text:
                                        _upiId.isNotEmpty
                                            ? "Scan this QR to pay via UPI ($_upiId)"
                                            : "Scan this QR to make payment",
                                  );
                                } else {
                                  print("Failed to download image");
                                }
                              } catch (e) {
                                print("Error sharing QR: $e");
                              }
                            },

                            icon: const Icon(
                              Icons.share,
                              size: 16,
                              color: Color.fromRGBO(31, 177, 152, 1),
                            ),
                            label: const Text(
                              "Share QR",
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                color: Color.fromRGBO(31, 177, 152, 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Avatar on top of card
                    Positioned(
                      top: 20,
                      left: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.grey[200],
                          child: ClipOval(
                            child:
                                profileImageUrl != null &&
                                        profileImageUrl!.isNotEmpty
                                    ? Image.network(
                                      "${ApiConstants.serverUrl}$profileImageUrl",
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,

                                      // 🔥 While loading
                                      loadingBuilder: (
                                        context,
                                        child,
                                        loadingProgress,
                                      ) {
                                        if (loadingProgress == null)
                                          return child;
                                        return const Icon(
                                          Icons.person,
                                          size: 35,
                                          color: Colors.grey,
                                        );
                                      },

                                      // 🔥 If error
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return const Icon(
                                          Icons.person,
                                          size: 35,
                                          color: Colors.grey,
                                        );
                                      },
                                    )
                                    : const Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.grey,
                                    ),
                          ),
                        ),
                      ),
                    ),

                    // Primary Account & Delete outside the card
                    Positioned(
                      top: 20,
                      left: 20,
                      right: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Primary Account",
                            style: TextStyle(
                              color: Color.fromRGBO(31, 177, 152, 1),
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _editUpiDialog,
                                child: const Text(
                                  "Edit",
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              GestureDetector(
                                onTap: () async {
                                  await UserPreferences.saveUpiId("");
                                  setState(() {
                                    _upiId = "";
                                  });
                                },
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
