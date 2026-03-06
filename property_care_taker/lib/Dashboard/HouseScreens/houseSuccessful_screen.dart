import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/houseDetails_Screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';

class HouseSuccessScreen extends StatelessWidget {
  final Map<String, String> houseData;
  final String propertyId;

  const HouseSuccessScreen({
    super.key,
    required this.houseData,
    required this.propertyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E), // Dark background from Figma
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: 367,
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  //SizedBox(height: 56,),
                  // Checkmark Icon
                  Padding(
                    padding: EdgeInsets.only(top: 35),
                    child: Container(
                      height: 84,
                      width: 84,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(222, 250, 246, 1),
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        child: const Icon(
                          Icons.thumb_up,
                          color: Color.fromRGBO(31, 177, 152, 1),
                          size: 55,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Title Text
                  const Text(
                    'House Added!',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      color: Color.fromRGBO(31, 177, 152, 1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 11),

                  // Subtext
                  SizedBox(
                    width: 218,
                    height: 41,
                    child: const Text(
                      'Your property has been added successfully',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 37),

                  // Done Button
                  SizedBox(
                    width: 120,
                    height: 41,
                    child: ElevatedButton(
                      onPressed: () async {
                        // Retrieve token from SharedPreferences
                        final token = await UserPreferences.getToken();

                        if (token == null || token.isEmpty) {
                          // Handle missing token
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Token not found. Please login again.",
                              ),
                            ),
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => HouseDetailsScreen(
                                  propertyId: houseData['id']!,
                                  token: token,
                                ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromRGBO(
                          31,
                          177,
                          152,
                          0.7,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        elevation: 4,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text(
                        'DONE',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
