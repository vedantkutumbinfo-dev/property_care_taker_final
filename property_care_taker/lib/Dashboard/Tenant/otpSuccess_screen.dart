import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/Tenant/setPassword_screen.dart';
import 'package:property_care_taker/Screens/setPassword_screen.dart';

class tenentOTPSuccessScreen extends StatefulWidget {
  final String mobileNumber;
  

  const tenentOTPSuccessScreen({
    super.key,
    required this.mobileNumber,
  });

  @override
  State<tenentOTPSuccessScreen> createState() => _tenentOTPSuccessScreenState();
}

class _tenentOTPSuccessScreenState extends State<tenentOTPSuccessScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E), // Dark background from Figma
      body: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 32, right: 31, top: 283, bottom: 282),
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
                Padding(
                  padding: const EdgeInsets.only(top: 35),
                  child: Container(
                    height: 84,
                    width: 84,
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(222, 250, 246, 1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Color.fromRGBO(31, 177, 152, 1),
                      size: 55,
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                const Text(
                  'OTP Verified Successful',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    color: Color.fromRGBO(31, 177, 152, 1),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 11),

                const Text(
                  'OTP Verified',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 37),

                SizedBox(
                  width: 225, 
                  height: 41,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => tenentSetPasswordScreen(userName: widget.mobileNumber,),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(31, 177, 152, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      elevation: 4,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'SET NEW PASSWORD',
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
