import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Screens/registrationSuccessful_screen.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';
import 'package:property_care_taker/Utils/sharedPreferences.dart';
import 'package:property_care_taker/Utils/api_constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  int selectedTab = 0; // 0 = Caretaker, 1 = Tenant

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();

  Future<void> registerUser() async {
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    final url = selectedTab == 0
        ? ApiConstants.brokerRegister
        : ApiConstants.tenantRegister;

    final body = selectedTab == 0
        ? {
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "mobileNumber": mobileController.text.trim(),
            "password": passwordController.text.trim(),
            "confirmPassword": confirmPasswordController.text.trim(),
          }
        : {
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "mobileNumber": mobileController.text.trim(),
            "address1": address1Controller.text.trim(),
            "address2": address2Controller.text.trim(),
            "password": passwordController.text.trim(),
            "confirmPassword": confirmPasswordController.text.trim(),
          };

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['success'] == true) {
      await UserPreferences.saveUserData(
        userId: responseData['data']['_id'],
        token: '',
        name: responseData['data']['name'] ?? '',
        email: responseData['data']['email'] ?? '',
        mobileNumber: responseData['data']['mobileNumber'] ?? '',
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RegistrationSuccessScreen(
            name: responseData['data']['name'],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(responseData['message'] ?? 'Registration failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

                  Image.asset(
                    'assets/images/splash_logo.png',
                    height: 65.h,
                  ),

                  SizedBox(height: 8.h),

                  Text(
                    "Property Care Taker",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: const Color.fromRGBO(18, 94, 81, 1),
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
                          color: Colors.black26,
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
                                _userTypeTab("CARETAKER", 0),
                                _userTypeTab("TENANT", 1),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              width: double.infinity,
                              height: 1.h,
                              color: const Color(0xFFDDDDDD),
                            ),
                            AnimatedAlign(
                              duration:
                                  const Duration(milliseconds: 250),
                              alignment: selectedTab == 0
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Container(
                                width: 0.5.sw - 48.w,
                                height: 2.h,
                                color: selectedTab == 1
                                    ? const Color(0xFFFF3D00)
                                    : const Color(0xFF1E2A3A),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 25.h),

                        Text(
                          "Sign up",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color:
                                const Color.fromRGBO(18, 94, 81, 1),
                          ),
                        ),

                        SizedBox(height: 20.h),

                        _field(
                          nameController,
                          selectedTab == 0
                              ? "Caretaker Full Name"
                              : "Tenant Full Name",
                        ),
                        _field(mobileController, "Mobile Number",
                            type: TextInputType.phone),
                        _field(emailController, "Email Id",
                            type: TextInputType.emailAddress),

                        _field(passwordController, "Password",
                            obscure: true),
                        _field(confirmPasswordController,
                            "Confirm Password",
                            obscure: true),

                        if (selectedTab == 1) ...[
                          _field(address1Controller, "Address 1"),
                          _field(address2Controller, "Address 2"),
                        ],

                        SizedBox(height: 30.h),

                        ElevatedButton(
                          onPressed: registerUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF1FB198),
                            padding: EdgeInsets.symmetric(
                                horizontal: 40.w, vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(15.r),
                            ),
                          ),
                          child: Text(
                            "CREATE ACCOUNT",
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
                              "Already have an account ? ",
                              style: TextStyle(fontSize: 13.sp),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const SignInScreen(),
                                ),
                              ),
                              child: Text(
                                "Sign in",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  decoration:
                                      TextDecoration.underline,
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

  Widget _userTypeTab(String text, int index) {
    final isSelected = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? (index == 1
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

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: type,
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
