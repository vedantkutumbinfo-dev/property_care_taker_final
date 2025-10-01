import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';

class PGDetailsScreen extends StatefulWidget {
  final String propertyId;
  final String token;

  const PGDetailsScreen({super.key, required this.propertyId, required this.token});

  @override
  State<PGDetailsScreen> createState() => _PGDetailsScreenState();
}

class _PGDetailsScreenState extends State<PGDetailsScreen> {
  Map<String, dynamic>? propertyDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProperty();
  }

  /// Fetch property by ID
  Future<Map<String, dynamic>> fetchPropertyById(String id, String token) async {
    log("Fetching property details for ID: $id");
    log("Token being used: $token");

    if (id.isEmpty) {
      throw Exception("Property ID cannot be empty");
    }

    final response = await http.get(
      Uri.parse(
        "https://pct-backend-production-e752.up.railway.app/api/pg/fetch?id=$id",
      ),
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
        throw Exception("Property not found");
      }
    } else {
      throw Exception("Failed to load property");
    }
  }

  Future<void> fetchProperty() async {
    try {
      log("Fetching property details for ID(in AppDetailsScreen): ${widget.propertyId}");
      final property = await fetchPropertyById(widget.propertyId, widget.token);

      log("Raw property response: $property");

      if (property != null) {
        final normalizedData = <String, String>{
          'id': property['_id']?.toString() ?? '',
          'name': property['name']?.toString() ?? '',
          'address':
              '${property['pgAddress1'] ?? property['propertyAddress1'] ?? ''} '
              '${property['pgAddress2'] ?? property['propertyAddress2'] ?? ''}',
          'ownerName': property['ownerName']?.toString() ?? '',
          'email': property['email']?.toString() ?? '',
          'mobile': property['mobileNumber']?.toString() ?? '',
          'alternateMobile': property['altMoNo']?.toString() ?? '',
          'ownerAddress': property['ownerAddress']?.toString() ?? '',
          'wing': '',
          'flatNumber': '',
          'flatType': '',
          'roomNumber': '',
          'bedNumber': '',
        };

        // Handle PG/House/Apartment variations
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
            normalizedData['ownerAddress'] = flat['ownerAddress']?.toString() ?? '';
          }
        }

        // For PG: handle flats → rooms → beds
        if (property['flats'] != null &&
            property['flats'] is List &&
            property['flats'].isNotEmpty) {
          final flat = property['flats'][0];
          normalizedData['wing'] = flat['wing']?.toString() ?? '';
          normalizedData['flatNumber'] = flat['flatNumber']?.toString() ?? '';
          normalizedData['flatType'] = flat['flatType']?.toString() ?? '';

          if (flat['rooms'] != null &&
              flat['rooms'] is List &&
              flat['rooms'].isNotEmpty) {
            final room = flat['rooms'][0];
            normalizedData['roomNumber'] = room['roomNumber']?.toString() ?? '';

            if (room['beds'] != null &&
                room['beds'] is List &&
                room['beds'].isNotEmpty) {
              final bed = room['beds'][0];
              normalizedData['bedNumber'] = bed['bedNumber']?.toString() ?? '';
            }
          }
        }

        setState(() {
          propertyDetails = normalizedData;
          isLoading = false;
        });

        log("Property normalized: $normalizedData");
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("Error fetching property: $e");
      setState(() => isLoading = false);
    }
  }

  buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),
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
  build(BuildContext context) {
    if (isLoading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  if (propertyDetails == null) {
    return const Scaffold(
      body: Center(child: Text("No property details found")),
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
                builder: (context) => Container(
                  color: const Color(0xFF00A187),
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
                    "PG Details",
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
                    width: 72,
                    height: 2,
                    color: Color.fromRGBO(31, 177, 152, 1),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: 430,
                color: Color.fromRGBO(31, 177, 152, 1),
                child: Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: const Text(
                    "PG Details",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              buildDetailRow("Name", propertyDetails?['name']),
              buildDetailRow("Wing", propertyDetails?['wing']),
              buildDetailRow("Type of Flat", propertyDetails?['flatType']),
              buildDetailRow("Flat Number", propertyDetails?['flatNumber']),
              buildDetailRow("Room Number", propertyDetails?['roomNumber']),
              buildDetailRow("Bed Number", propertyDetails?['bedNumber']),
              buildDetailRow("Address", propertyDetails?['address']),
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
              buildDetailRow("Name", propertyDetails?['ownerName']),
              buildDetailRow("Mobile Number", propertyDetails?['mobile']),
              buildDetailRow("Alternate Number", propertyDetails?['alternateMobile']),
              buildDetailRow("Email Id", propertyDetails?['email']),
              buildDetailRow("Address", propertyDetails?['ownerAddress']),
              const SizedBox(height: 30),
              const SizedBox(height: 45),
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
