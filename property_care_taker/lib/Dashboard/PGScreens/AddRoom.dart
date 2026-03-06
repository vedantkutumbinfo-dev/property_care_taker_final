import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PGFlatDetailsAddRoomScreen extends StatelessWidget {
  final Map<String, dynamic> flatData;
  final String pgId;

  PGFlatDetailsAddRoomScreen({
    super.key,
    required this.flatData,
    required this.pgId,
  });

  /// ✅ ONLY room number controller
  final TextEditingController roomNumberController = TextEditingController();

  /// ---------------- ADD ROOM LOGIC ----------------
  Future<void> addRoom(BuildContext context) async {
    if (roomNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter room number")));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Session expired")));
      return;
    }

    /// Existing rooms
    List<Map<String, dynamic>> existingRooms = List<Map<String, dynamic>>.from(
      flatData['rooms'] ?? [],
    );

    /// ❗ Prevent duplicate room number
    final newRoomNumber = int.parse(roomNumberController.text.trim());
    final alreadyExists = existingRooms.any(
      (r) => r['roomNumber'] == newRoomNumber,
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Room already exists")));
      return;
    }

    /// ✅ Create room (AUTO 1 bed for backend compatibility)
    Map<String, dynamic> newRoom = {
      "roomNumber": newRoomNumber,
      "beds": [
        {"bedNumber": 1, "noticeTenentId": null, "bookedTenentId": null},
      ],
    };

    existingRooms.add(newRoom);

    final body = {
      "pgId": pgId,
      "flatId": flatData['flatId'],
      "rooms": existingRooms,
    };

    final response = await http.put(
      Uri.parse(ApiConstants.editFlat),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
        "x-access-token": token,
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      Navigator.pop(context, true); // 🔥 refresh previous screen
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to add room")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// ---------- HEADER ----------
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  Text(
                    "Flat ${flatData['wing']} ${flatData['flatNumber']}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ---------- FLAT DETAILS ----------
                    const Text(
                      "FLAT DETAILS",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF125E51),
                      ),
                    ),
                    const SizedBox(height: 12),

                    detailRow("PG Name", flatData['pgName']),
                    detailRow("Wing", flatData['wing']),
                    detailRow("Flat Number", flatData['flatNumber']),
                    detailRow("Flat Type", flatData['flatType']),

                    const SizedBox(height: 30),

                    const Text(
                      "OWNER DETAILS",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF125E51),
                      ),
                    ),

                    const SizedBox(height: 12),

                    detailRow("Owner Name", flatData['ownerName']),
                    detailRow("Mobile", flatData['mobile']),
                    detailRow("Alt Mobile", flatData['alternateMobile']),
                    detailRow("Email", flatData['email']),
                    detailRow("Owner Address", flatData['ownerAddress']),

                    const SizedBox(height: 30),

                    /// ---------- ADD ROOM ----------
                    const Text(
                      "ADD NEW ROOM",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF125E51),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: roomNumberController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Room Number",
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF1FB198)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    /// ---------- BUTTON ----------
                    Center(
                      child: ElevatedButton(
                        onPressed: () => addRoom(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F3E5C),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "ADD ROOM",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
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

  /// ---------- SMALL HELPER ----------
  Widget detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ),
          Text(
            value?.toString() ?? "-",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
