import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/home_Screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:provider/provider.dart';

class HouseDetailsScreen extends StatefulWidget {
  
  final String propertyId;
  final String token;

  const HouseDetailsScreen({super.key, required this.propertyId, required this.token,});

  @override
  State<HouseDetailsScreen> createState() => _HouseDetailsScreenState();
}

class _HouseDetailsScreenState extends State<HouseDetailsScreen> {

  Map<String, dynamic>? houseDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHouse();
  }
  /// Fetch house by ID
  Future<Map<String, dynamic>> fetchhouseById(String id, String token) async {
    log("Fetching house details for ID: $id");
    log("Token being used: $token");

    if (id.isEmpty) {
      throw Exception("house ID cannot be empty");
    }
    final url = Uri.parse("${ApiConstants.fetchHouseById}?id=$id");

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-access-token': token,
      },
    );

    log("Response status: ${response.statusCode}");
    log("Response body: ${response.body}");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body['success'] == true && body['data'] != null) {
        return body['data'];
      } else {
        throw Exception("house not found");
      }
    } else {
      throw Exception("Failed to load house");
    }
  }

  // IN THIS METHOD 'fetchhouseById' METHOD IS ADDED   
  Future<void> fetchHouse() async {
    try {
      log("Fetching house details for ID: ${widget.propertyId}");

      final house = await fetchhouseById(widget.propertyId, widget.token);

      log("Raw house response: $house");

      if (house != null) {
        // Normalize data for UI
        final normalizedData = <String, String>{
          'id': house['_id']?.toString() ?? '',
          'name': house['name']?.toString() ?? '',
          'address':
              '${house['houseAddress1'] ?? ''} ${house['houseAddress2'] ?? ''}',
          'ownerName': house['ownerName']?.toString() ?? '',
          'email': house['email']?.toString() ?? '',
          'mobile': house['mobileNumber']?.toString() ?? '',
          'alternateMobile': house['altMoNo']?.toString() ?? '',
          'ownerAddress': house['ownerAddress']?.toString() ?? '',
          'wing': '', // Not in your backend
          'flatNumber': '',
          'flatType': '',
        };

        // Fetch first flat directly from house['flats']
        if (house['flats'] != null &&
            house['flats'] is List &&
            house['flats'].isNotEmpty) {
          final flat = house['flats'][0];
          normalizedData['flatNumber'] = flat['flatNumber']?.toString() ?? '';
          normalizedData['flatType'] = flat['flatType']?.toString() ?? '';
        }

        setState(() {
          houseDetails = normalizedData;
          isLoading = false;
        });

        log("House normalized: $normalizedData");
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("Error fetching house: $e");
      setState(() => isLoading = false);
    }
  }


  Widget buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label text (left-aligned)
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          //const SizedBox(width: 40,),

          // Colon aligned at fixed position
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),

          // Value (flexible width)
          Expanded(
            flex: 5,
            child: Text(
              value ?? '',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder:
                    (context) => Container(
                      color: const Color(0xFF00A187),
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
                                    builder: (context) => PropertyListScreen(),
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
                          Text(
                            houseDetails?['name'] ?? 'house',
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
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: const Center(
                  child: Text(
                    "House Details",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: Color.fromRGBO(31, 177, 152, 1),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  const Divider(thickness: 1.5),
                  Container(
                    width: 97, // Width of the green patch
                    height: 2, // Height of the green patch
                    color: Color.fromRGBO(31, 177, 152, 1),
                  ),
                ],
              ),
              const SizedBox(height: 20,),
              Container(
                width: 430,
                color: Color.fromRGBO(31, 177, 152, 1),
                child: Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: const Text(
                    "House Details",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          
              buildDetailRow("Name", houseDetails?['name']),
              buildDetailRow("Wing", houseDetails?['wing']),
              buildDetailRow("Type of Flat", houseDetails?['flatType']),
              buildDetailRow("Flat Number", houseDetails?['flatNumber']),
              buildDetailRow("Address", houseDetails?['address']),
          
              const SizedBox(height: 20),
          
              Container(
                width: 430,
                color: Color.fromRGBO(31, 177, 152, 1),
                child: Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: const Text(
                    "Owner Details",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          
              buildDetailRow("Name", houseDetails?['ownerName']),
              buildDetailRow("Mobile Number", houseDetails?['mobile']),
              buildDetailRow("Alternate Number", houseDetails?['alternateMobile']),
              buildDetailRow("Email Id", houseDetails?['email']),
              buildDetailRow("Address", houseDetails?['ownerAddress']),
          
              const SizedBox(height: 30),
              const SizedBox(height: 45),
          
              // Image at the bottom
              Center(
                child: Image.asset(
                  'assets/images/addProperty.png',
                  height: 262,
                  width: 470,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
