import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/Tenant/forgotPassword_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/homePage_screen.dart';
import 'package:property_care_taker/Dashboard/home_Screen.dart';
import 'package:property_care_taker/Screens/forgetPassword.dart';
import 'package:property_care_taker/Screens/signUp_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

enum UserType { tenant, broker }

class _SignInScreenState extends State<SignInScreen> {
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = false;
  UserType selectedUserType = UserType.broker;

  Future<void> loginUser() async {
    final backendUrl =
        selectedUserType == UserType.broker
            ? ApiConstants.brokerLogin
            : ApiConstants.tenantLogin;

    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userName': userNameController.text.trim(),
          'password': passwordController.text.trim(),
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        final token = responseData['token'] ?? '';
        await prefs.setString('token', token);

        if (selectedUserType == UserType.broker) {
          final broker = responseData['data'];
          await UserPreferences.saveUserData(
            userId: broker['_id'] ?? '',
            token: token,
            name: broker['name'] ?? '',
            email: broker['email'] ?? '',
            mobileNumber: broker['mobileNumber'] ?? '',
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          final tenantId = responseData['tenentId'] ?? '';
          await UserPreferences.saveUserData(
            token: token,
            userId: tenantId,
            name: '',
            email: '',
            mobileNumber: '',
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TenantHomePageScreen(tenantId: tenantId),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Login failed')),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Something went wrong')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          _bgCircle(top: -70.h, left: 0),
          _bgCircle(top: 0, left: -100.w),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 55.h),

                  Image.asset('assets/images/splash_logo.png', height: 70.h),

                  SizedBox(height: 10.h),

                  Text(
                    "Property Care Taker",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// CARD
                  Container(
                    width: 1.sw,
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromARGB(66, 41, 41, 41),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        /// USER TYPE TOGGLE
                        Column(
                          children: [
                            Row(
                              children: [
                                _userTypeTab("CARETAKER", UserType.broker),
                                _userTypeTab("TENANT", UserType.tenant),
                              ],
                            ),

                            SizedBox(height: 6.h),

                            /// BASE DIVIDER
                            Container(
                              width: double.infinity,
                              height: 1.h,
                              color: const Color(0xFFDDDDDD),
                            ),

                            /// ACTIVE INDICATOR
                            AnimatedAlign(
                              duration: const Duration(milliseconds: 250),
                              alignment:
                                  selectedUserType == UserType.broker
                                      ? Alignment.centerLeft
                                      : Alignment.centerRight,
                              child: Container(
                                width: 0.5.sw - 48.w,
                                height: 2.h,
                                color:
                                    selectedUserType == UserType.tenant
                                        ? const Color(
                                          0xFFFF3D00,
                                        ) // TENANT color (rgba(255,61,0,1))
                                        : const Color(
                                          0xFF1E2A3A,
                                        ), // CARETAKER color
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                       

                        SizedBox(height: 70.h),

                        _inputField(userNameController, "Mobile / Email"),
                        _inputField(
                          passwordController,
                          "Password",
                          obscure: true,
                        ),

                        SizedBox(height: 8.h),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: rememberMe,
                                    onChanged: (v) {
                                      setState(() => rememberMe = v!);
                                    },
                                    activeColor: const Color(0xFF1FB198),
                                  ),
                                  Text(
                                    "Remember me",
                                    style: TextStyle(fontSize: 12.sp),
                                  ),
                                ],
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              selectedUserType ==
                                                      UserType.broker
                                                  ? const ForgotPasswordScreen()
                                                  : const tenentForgotPasswordScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Forget password?",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 20.h),

                        ElevatedButton(
                          onPressed: loginUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1FB198),
                            padding: EdgeInsets.symmetric(
                              horizontal: 50.w,
                              vertical: 12.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                          ),
                          child: Text(
                            "LOG IN",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        SizedBox(height: 16.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account ? ",
                              style: TextStyle(fontSize: 13.sp),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignUpScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Sign up",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),

          /// CENTER IMAGE
          Positioned(
            top: 200.h,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Image.asset('assets/images/SignIn_logo.png', height: 135.h),
                SizedBox(height: 2.h),
                Text(
                  "Sign in",
                  style: TextStyle(
                    fontSize: 21.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromRGBO(18, 94, 81, 1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bgCircle({required double top, required double left}) {
    return Positioned(
      top: top,
      left: left,
      child: Container(
        width: 200.w,
        height: 200.h,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x4D1FB198),
        ),
      ),
    );
  }

  Widget _userTypeTab(String text, UserType type) {
    final isSelected = selectedUserType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedUserType = type);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color:
                    isSelected
                  ? (type == UserType.tenant
                      ? const Color(0xFFFF3D00)
                      : const Color(0xFF1E2A3A))
                  : const Color(0xFF9E9E9E),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 14.sp),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1FB198)),
          ),
        ),
      ),
    );
  }
}
