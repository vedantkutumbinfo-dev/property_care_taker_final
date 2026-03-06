import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class AddHouseFlatScreen extends StatefulWidget {
  final String houseId;
  final List<Map<String, dynamic>> existingFlats;

   
  const AddHouseFlatScreen({super.key, required this.houseId,required this.existingFlats,});

  @override
  State<AddHouseFlatScreen> createState() => _AddHouseFlatScreenState();
}

class _AddHouseFlatScreenState extends State<AddHouseFlatScreen> {
  final TextEditingController buildingNameCtrl = TextEditingController();
  final TextEditingController flatTypeCtrl = TextEditingController();
  final TextEditingController flatNumberCtrl = TextEditingController();

  final TextEditingController address1Ctrl = TextEditingController();
  final TextEditingController address2Ctrl = TextEditingController();

  final TextEditingController ownerNameCtrl = TextEditingController();
  final TextEditingController mobileCtrl = TextEditingController();
  final TextEditingController altMobileCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController ownerAddressCtrl = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchHouseDetails(); // 🔥 AUTO-FILL HOUSE DATA
  }

  Future<void> addFlat() async {
    final newFlatNumber = flatNumberCtrl.text.trim();

if (newFlatNumber.isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Flat number is required")),
  );
  return;
}

// 🔴 CHECK DUPLICATE
bool alreadyExists = widget.existingFlats.any(
  (flat) => flat["flatNumber"].toString() == newFlatNumber,
);
if (alreadyExists) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Flat number already exists in this wing"),
      backgroundColor: Colors.red,
    ),
  );
  return;
}
    
    if (flatNumberCtrl.text.isEmpty) return;

    setState(() => isLoading = true);

    try {
      log("🟢 SAVE CLICKED");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final requestBody = {
        "appartmentId": widget.houseId,
        "flatNumber": int.parse(flatNumberCtrl.text.trim()),
        "flatType": flatTypeCtrl.text.trim(),
        "status": "Available",
      };

      log("📤 REQUEST BODY => ${jsonEncode(requestBody)}");

      final response = await http.put(
        Uri.parse(ApiConstants.addFlat),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
        body: jsonEncode(requestBody),
      );

      log("📥 RESPONSE STATUS => ${response.statusCode}");
      log("📥 RESPONSE BODY => ${response.body}");

      if (response.statusCode == 200) {
        log("✅ FLAT SAVED SUCCESSFULLY IN BACKEND");

        Navigator.pop(context, {
          "flatId": "temp_${DateTime.now().millisecondsSinceEpoch}",
          "flatNumber": flatNumberCtrl.text.trim(),
          "flatType": flatTypeCtrl.text.trim(),
          "status": "Available",
          "tenants": <String>[],
        });
      } else {
        // 🔥 HANDLE BACKEND ERROR PROPERLY
        final msg =
            jsonDecode(response.body)["message"] ?? "Failed to add flat";

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      log("🔥 EXCEPTION => $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Something went wrong")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchHouseDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final url = Uri.parse(
        "${ApiConstants.fetchHouseById}?id=${widget.houseId}",
      );

      final res = await http.get(
        url,
        headers: {'Content-Type': 'application/json', 'x-access-token': token},
      );

      if (res.statusCode != 200) return;

      final body = jsonDecode(res.body);
      final house = body['data'];

      // 🔥 AUTO-FILL CONTROLLERS
      buildingNameCtrl.text = house['name'] ?? '';
      address1Ctrl.text = house['houseAddress1'] ?? '';
      address2Ctrl.text = house['houseAddress2'] ?? '';

      ownerNameCtrl.text = house['ownerName'] ?? '';
      mobileCtrl.text = house['mobileNumber'] ?? '';
      altMobileCtrl.text = house['altMoNo'] ?? '';
      emailCtrl.text = house['email'] ?? '';
      ownerAddressCtrl.text = house['ownerAddress'] ?? '';
    } catch (e) {
      log("Fetch house error => $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          /// ================= HEADER (NOT TOUCHING STATUS BAR) =================
          SafeArea(
            bottom: false,
            child: Container(
              height: 60,
              color: const Color(0xFF1FB198),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  /// BACK BUTTON
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 26,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  /// TITLE
                  const Text(
                    "HOUSE",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// ================= BODY (SCROLLABLE) =================
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// FLAT DETAILS
                  const Text(
                    "FLAT DETAILS",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1FB198),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _field("Building Name", buildingNameCtrl, enabled: false),

                  Row(
                    children: [
                      const SizedBox(width: 12),
                      Expanded(child: _field("Type of Flat", flatTypeCtrl)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _field(
                          "Flat Number",
                          flatNumberCtrl,
                          keyboard: TextInputType.number,
                        ),
                      ),
                    ],
                  ),

                  _field("Address Line 1", address1Ctrl, enabled: false),
                  _field("Address Line 2", address2Ctrl, enabled: false),

                  const SizedBox(height: 20),

                  /// OWNER DETAILS
                  const Text(
                    "OWNER DETAILS",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1FB198),
                    ),
                  ),
                  const SizedBox(height: 14),

                  _field("Owner Name", ownerNameCtrl, enabled: false),

                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          "Mobile Number",
                          mobileCtrl,
                          enabled: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _field(
                          "Alternate Number",
                          altMobileCtrl,
                          enabled: false,
                        ),
                      ),
                    ],
                  ),

                  _field("Email Id", emailCtrl, enabled: false),
                  _field("Address", ownerAddressCtrl, enabled: false),

                  const SizedBox(height: 32),

                  /// SAVE BUTTON
                  Center(
                    child: SizedBox(
                      width: 110,
                      height: 38,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : addFlat,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E3A4F),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child:
                            isLoading
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Text(
                                  "SAVE",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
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
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 14),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1FB198),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _field(
    String hint,
    TextEditingController controller, {
    bool enabled = true,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboard,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: Colors.black87,
          ),
          disabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198)),
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198), width: 1.5),
          ),
        ),
      ),
    );
  }
}
