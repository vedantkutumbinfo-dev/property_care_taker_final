import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/houseDetails_Screen.dart';

class HouseSuccessScreen extends StatelessWidget {
  final Map<String, String> propertyData;
  const HouseSuccessScreen({super.key, required this.propertyData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E), // Dark background from Figma
      body: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 32,right: 31,top: 283,bottom: 282),
          child: Container(
            width: 367,
            height: 367,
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //SizedBox(height: 56,),
                // Checkmark Icon
                Padding(
                  padding:  EdgeInsets.only(top: 35),
                  child: Container(
                    height: 84,
                    width: 84 ,
                    padding:  EdgeInsets.all(12),
                    decoration:  BoxDecoration(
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
                    color: Color.fromRGBO(31, 177, 152,1),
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
                    onPressed: () {
                    Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                  (context) => HouseDetailsScreen(HouseData: propertyData,)
                                  ),
                                  );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(31, 177, 152, 0.7),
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
    );
  }
}
