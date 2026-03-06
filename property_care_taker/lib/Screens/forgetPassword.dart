import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Screens/otp_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _mobileController = TextEditingController();

  Future<void> _sendOtp() async {
    final String mobile = _mobileController.text.trim();

    if (mobile.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your mobile number")),
      );
      return;
    }

    final Uri url = Uri.parse(ApiConstants.brokerForgotPassword);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userName": mobile,
        }),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP sent successfully")),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OTPScreen(mobileNumber: mobile),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(responseData['message'] ?? 'Failed to send OTP'),
          ),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error sending OTP')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          /// Background Circles
          Positioned(
            top: -70.h,
            left: 0,
            child: Container(
              width: 200.w,
              height: 200.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x4D1FB198),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: -100.w,
            child: Container(
              width: 200.w,
              height: 200.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x4D1FB198),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 90.h),

                  /// Logo
                  Image.asset(
                    'assets/images/splash_logo.png',
                    height: 65.h,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Property Care Taker",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E3D3D),
                      fontFamily: 'Poppins',
                    ),
                  ),

                  SizedBox(height: 30.h),

                  /// Card
                  Container(
                    width: 1.sw,
                    margin: EdgeInsets.symmetric(horizontal: 24.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 28.h,
                    ),
                    constraints: BoxConstraints(maxWidth: 390.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromRGBO(0, 0, 0, 0.25),
                          blurRadius: 30.r,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            "Forget Password",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: const Color(0xFF1E3D3D),
                            ),
                          ),
                        ),

                        SizedBox(height: 36.h),

                        Text(
                          "Please Enter Your Mobile Number",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: const Color(0xFF707070),
                            fontFamily: 'Poppins',
                          ),
                        ),

                        SizedBox(height: 10.h),

                        /// Mobile Input
                        TextField(
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 14.h,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12.r),
                              borderSide: const BorderSide(
                                color:
                                    Color.fromRGBO(31, 177, 152, 1),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12.r),
                              borderSide: const BorderSide(
                                color:
                                    Color.fromRGBO(31, 177, 152, 1),
                                width: 2,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 48.h),

                        /// Send OTP Button
                        Center(
                          child: SizedBox(
                            width: 220.w,
                            height: 42.h,
                            child: ElevatedButton(
                              onPressed: _sendOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF1FB198),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15.r),
                                ),
                                elevation: 6,
                              ),
                              child: Text(
                                "SEND OTP",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
}
