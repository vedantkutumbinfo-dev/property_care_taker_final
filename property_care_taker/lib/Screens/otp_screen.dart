import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Screens/otpSuccessful_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class OTPScreen extends StatefulWidget {
  final String mobileNumber;

  const OTPScreen({
    super.key,
    required this.mobileNumber,
  });

  @override
  State<OTPScreen> createState() => _OTPInputState();
}

class _OTPInputState extends State<OTPScreen> {
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  void _confirmOtp() async {
    String otp = _controllers.map((e) => e.text).join('');

    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter complete OTP")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.brokerVerifyOtp),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userName": widget.mobileNumber,
          "otp": otp,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                OTPSuccessScreen(mobileNumber: widget.mobileNumber),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "OTP verification failed"),
          ),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error verifying OTP")),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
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

                  /// OTP Card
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
                          offset: Offset(0, 10.h),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 12.h),
                        Text(
                          "Confirm Your OTP here",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: const Color(0xFF1E3D3D),
                          ),
                        ),

                        SizedBox(height: 36.h),

                        Text(
                          "OTP sent to ${widget.mobileNumber}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: const Color(0xFF707070),
                            fontFamily: 'Poppins',
                          ),
                        ),

                        SizedBox(height: 16.h),

                        /// OTP Boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            return Container(
                              width: 42.w,
                              height: 42.w,
                              margin:
                                  EdgeInsets.symmetric(horizontal: 8.w),
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                maxLength: 1,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  counterText: "",
                                  filled: true,
                                  fillColor: Colors.grey.shade200,
                                  contentPadding: EdgeInsets.zero,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(6.r),
                                    borderSide: const BorderSide(
                                      color:
                                          Color.fromRGBO(31, 177, 152, 1),
                                      width: 2,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(6.r),
                                    borderSide: const BorderSide(
                                      color:
                                          Color.fromRGBO(31, 177, 152, 1),
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value.isNotEmpty && index < 3) {
                                    FocusScope.of(context).requestFocus(
                                      _focusNodes[index + 1],
                                    );
                                  } else if (value.isEmpty && index > 0) {
                                    FocusScope.of(context).requestFocus(
                                      _focusNodes[index - 1],
                                    );
                                  }
                                },
                              ),
                            );
                          }),
                        ),

                        SizedBox(height: 48.h),

                        /// Confirm Button
                        SizedBox(
                          width: 230.w,
                          height: 42.h,
                          child: ElevatedButton(
                            onPressed: _confirmOtp,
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
                              "CONFIRM OTP",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white,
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
