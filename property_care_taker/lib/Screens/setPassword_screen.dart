import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Screens/setPasswordSuccessfuly_scren.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class SetPasswordScreen extends StatefulWidget {
  final String userName;

  const SetPasswordScreen({super.key, required this.userName});

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final TextEditingController _newPasswordController =
      TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;

  Future<void> _changePassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.brokerChangePassword),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userName": widget.userName,
          "newPassword": newPassword,
          "confirmPassword": confirmPassword,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const PasswordSuccessScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Something went wrong")),
        );
      }
    } catch (e) {
      log("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error while changing password")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          /// Background circles
          Positioned(
            top: -70.h,
            left: 0,
            child: Container(
              width: 200.w,
              height: 200.h,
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
              height: 200.h,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x4D1FB198),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 80.h),

                    /// Logo
                    Image.asset(
                      'assets/images/splash_logo.png',
                      height: 65.h,
                    ),
                    SizedBox(height: 8.h),

                    /// Title
                    Text(
                      "Property Care Taker",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        color: const Color(0xFF1E3D3D),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    /// Card
                    Container(
                      width: 1.sw,
                      constraints: BoxConstraints(maxWidth: 380.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 28.h,
                      ),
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
                          Text(
                            "Set Password",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: const Color(0xFF1E3D3D),
                            ),
                          ),

                          SizedBox(height: 24.h),

                          /// New Password
                          TextFormField(
                            controller: _newPasswordController,
                            obscureText: true,
                            decoration: _inputDecoration("New Password"),
                          ),

                          SizedBox(height: 28.h),

                          /// Confirm Password
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: true,
                            decoration:
                                _inputDecoration("Re-Enter Password"),
                          ),

                          SizedBox(height: 48.h),

                          /// Button
                          SizedBox(
                            width: 1.sw,
                            height: 44.h,
                            child: ElevatedButton(
                              onPressed:
                                  _isLoading ? null : _changePassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF1FB198),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(15.r),
                                ),
                                elevation: 6,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      height: 20.h,
                                      width: 20.w,
                                      child:
                                          const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "CHANGE PASSWORD",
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

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 14.sp,
        fontFamily: 'Poppins',
        color: const Color(0xFF707070),
      ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF1FB198)),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
      ),
    );
  }
}
