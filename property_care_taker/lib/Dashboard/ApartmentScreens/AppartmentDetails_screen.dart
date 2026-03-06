import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class AppartmentDetailsScreen extends StatefulWidget {
  final String propertyId;
  final String token;

  const AppartmentDetailsScreen({
    super.key,
    required this.propertyId,
    required this.token,
  });

  @override
  State<AppartmentDetailsScreen> createState() =>
      _AppartmentDetailsScreenState();
}

class _AppartmentDetailsScreenState extends State<AppartmentDetailsScreen> {
  Map<String, dynamic>? propertyDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProperty();
  }

  /// Fetch property by ID
  Future<Map<String, dynamic>> fetchPropertyById(
    String id,
    String token,
  ) async {
    log("Fetching property details for ID: $id");
    log("Token being used: $token");

    if (id.isEmpty) {
      throw Exception("Property ID cannot be empty");
    }

    final url = Uri.parse("${ApiConstants.fetchPropertyById}?id=$id");

    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json', 'x-access-token': token},
    );

    log("Response status: ${response.statusCode}");
    log("Response body: ${response.body}");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body['success'] == true && body['data'] != null) {
        return body['data'];
      } else {
        throw Exception("Property not found");
      }
    } else {
      throw Exception("Failed to load property");
    }
  }

  // IN THIS METHOD 'fetchPropertyById' METHOD IS ADDED
  Future<void> fetchProperty() async {
    try {
      log(
        "Fetching property details for ID(in AppDetailsScreen): ${widget.propertyId}",
      );
      final property = await fetchPropertyById(widget.propertyId, widget.token);

      log("Raw property response: $property");

      final normalizedData = <String, String>{
        'id': property['_id']?.toString() ?? '',
        'name': property['name']?.toString() ?? '',
        'address':
            '${property['propertyAddress1'] ?? ''} ${property['propertyAddress2'] ?? ''}',
        'ownerName': property['ownerName']?.toString() ?? '',
        'email': property['email']?.toString() ?? '',
        'mobile': property['mobileNumber']?.toString() ?? '',
        'alternateMobile': property['altMoNo']?.toString() ?? '',
        'ownerAddress': property['ownerAddress']?.toString() ?? '',
        'wing': '',
        'flatNumber': '',
        'flatType': '',
      };

      if (property['details'] != null &&
          property['details'] is List &&
          property['details'].isNotEmpty) {
        final detail = property['details'][0];

        normalizedData['wing'] = detail['wing']?.toString() ?? '';

        if (detail['flats'] != null &&
            detail['flats'] is List &&
            detail['flats'].isNotEmpty) {
          final flat = detail['flats'][0];
          normalizedData['flatNumber'] = flat['flatNumber']?.toString() ?? '';
          normalizedData['flatType'] = flat['flatType']?.toString() ?? '';
          normalizedData['ownerName'] = flat['ownerName']?.toString() ?? '';
          normalizedData['email'] = flat['email']?.toString() ?? '';
          normalizedData['mobile'] = flat['mobileNumber']?.toString() ?? '';
          normalizedData['alternateMobile'] = flat['altMoNo']?.toString() ?? '';
          normalizedData['ownerAddress'] =
              flat['ownerAddress']?.toString() ?? '';
        }
      }

      setState(() {
        propertyDetails = normalizedData;
        isLoading = false;
      });

      log("Property normalized: $normalizedData");
    } catch (e) {
      log("Error fetching property: $e");
      setState(() => isLoading = false);
    }
  }

  Widget buildDetailRow(String label, String? value) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LABEL
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ),

        const SizedBox(
          width: 10,
          child: Text(
            ":",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 20),

        // VALUE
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
                            propertyDetails?['name'] ?? 'Property',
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
                    "Apartment Details",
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
                    width: 131, // Width of the green patch
                    height: 2, // Height of the green patch
                    color: Color.fromRGBO(31, 177, 152, 1),
                  ),
                ],
              ),
              

              Container(
                width: 430,
                color: Color.fromRGBO(31, 177, 152, 1),
                child: Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: const Text(
                    "Flat Details",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              buildDetailRow(
                "Building Name ",
                propertyDetails?['name'],
                
              ),
              buildDetailRow(
                "Wing",
                propertyDetails?['wing'],
                
              ),
              buildDetailRow(
                "Type of Flat",
                propertyDetails?['flatType'],
                
              ),
              buildDetailRow(
                "Flat Number",
                propertyDetails?['flatNumber'],
               
              ),
              buildDetailRow(
                "Address line 1",
                propertyDetails?['address'],
               
              ),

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

              buildDetailRow(
                "Owner Name",
                propertyDetails?['ownerName'],
               
              ),
              buildDetailRow(
                "Mobile Number",
                propertyDetails?['mobile'],
               
              ),
              buildDetailRow(
                "Alternate Number",
                propertyDetails?['alternateMobile'],
              ),
              buildDetailRow("Email Id", propertyDetails?['email']),
              buildDetailRow("Address", propertyDetails?['ownerAddress']),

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
