import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/Tenant/forgotPassword_screen.dart';
import 'package:property_care_taker/Dashboard/Tenant/homePage_screen.dart';
import 'package:property_care_taker/Dashboard/home_Screen.dart';
import 'package:property_care_taker/Screens/forgetPassword.dart';
import 'package:property_care_taker/Screens/signUp_screen.dart';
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
  UserType selectedUserType = UserType.broker; // default to Broker

  // Dynamic URLs for forgot-password flow
  String getForgotPasswordUrl() {
    final url =
        selectedUserType == UserType.tenant
            ? 'https://pct-backend-production-e752.up.railway.app/api/tenent/forgot-password'
            : 'https://pct-backend-production-e752.up.railway.app/api/broker/forgot-password';
    log("ForgotPassword URL: $url");
    return url;
  }

  String getVerifyOtpUrl() {
    final url =
        selectedUserType == UserType.tenant
            ? 'https://pct-backend-production-e752.up.railway.app/api/tenent/verify-otp'
            : 'https://pct-backend-production-e752.up.railway.app/api/broker/verify-otp';
    log("VerifyOtp URL: $url");
    return url;
  }

  String getChangePasswordUrl() {
    final url =
        selectedUserType == UserType.tenant
            ? 'https://pct-backend-production-e752.up.railway.app/api/tenent/change-password'
            : 'https://pct-backend-production-e752.up.railway.app/api/broker/change-password';
    log("ChangePassword URL: $url");
    return url;
  }

  // Login function
  Future<void> loginUser() async {
    final String backendUrl =
        selectedUserType == UserType.broker
            ? 'https://pct-backend-production-e752.up.railway.app/api/broker/login'
            : 'https://pct-backend-production-e752.up.railway.app/api/tenent/login';

    log(
      "Selected tab: ${selectedUserType == UserType.broker ? "Broker" : "Tenant"}",
    );
    log("Backend URL: $backendUrl");
    log(
      "Sending login request with userName: ${userNameController.text.trim()}",
    );

    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userName': userNameController.text.trim(),
          'password': passwordController.text.trim(),
        }),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.body}");

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        log("Login success");

        final prefs = await SharedPreferences.getInstance();
        if (selectedUserType == UserType.broker) {
          final String token = responseData['token'] ?? '';
          await prefs.setString('token', token);
          log("Broker token saved: $token");

          final broker = responseData['data'];
          await UserPreferences.saveUserData(
            userId: broker['_id'] ?? '',
            token: token,
            name: broker['name'] ?? '',
            email: broker['email'] ?? '',
            mobileNumber: broker['mobileNumber'] ?? '',
          );
          log("Broker data saved in preferences");

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );
          log("Navigated to Broker HomeScreen");
        } else {
          final String token = responseData['token'] ?? ''; // tenant token
          await prefs.setString('token', token);

          final tenantId = responseData['tenentId'] ?? '';

          log("Tenant profile response: ${response.body}"); 
          final tenant = responseData['data'] ?? {};
          log("Resolved tenantId: $tenantId");

          // Save tenantId + token, leave others empty for now
          await UserPreferences.saveUserData(
            token: token,
            userId: tenantId, // store tenantId
            name: "", // backend didn’t return
            email: "", // backend didn’t return
            mobileNumber: "", // backend didn’t return
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TenantHomePageScreen(tenantId: tenantId),
            ),
          );
        }
      } else {
        log("Login failed: ${responseData['message']}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Login failed')),
        );
      }
    } catch (e) {
      log("Exception during login: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong.')));
    }
  }

  // Forgot Password
  void handleForgotPassword(String emailOrMobile) async {
    final url = getForgotPasswordUrl();
    log(
      "Initiating Forgot Password flow for ${selectedUserType == UserType.broker ? "Broker" : "Tenant"}",
    );

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'emailOrMobile': emailOrMobile}),
      );

      log("Forgot Password response status: ${response.statusCode}");
      log("Forgot Password response body: ${response.body}");

      if (response.statusCode == 200) {
        log("OTP sent successfully");
        // Navigate to OTP screen here if needed
      } else {
        log("Forgot Password failed");
      }
    } catch (e) {
      log("Exception in Forgot Password: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Positioned(
              top: -70,
              left: 0,
              child: Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x4D1FB198),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: -100,
              child: Container(
                width: 200,
                height: 200,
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
                    const SizedBox(height: 50),
                    Padding(
                      padding: const EdgeInsets.only(left: 98, right: 98),
                      child: SizedBox(
                        width: 203,
                        height: 105,
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/images/splash_logo.png',
                              height: 65,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Property Care Taker",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: Color.fromRGBO(0, 0, 0, 0.8),
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    Padding(
                      padding: const EdgeInsets.only(left: 30, right: 30),
                      child: SizedBox(
                        width: 370,
                        height: 495,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromARGB(66, 41, 41, 41),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedUserType =
                                          selectedUserType == UserType.broker
                                              ? UserType.tenant
                                              : UserType.broker;
                                    });
                                    log(
                                      "Switched tab to: ${selectedUserType == UserType.broker ? "Broker" : "Tenant"}",
                                    );
                                  },
                                  child: Image.asset(
                                    selectedUserType == UserType.broker
                                        ? 'assets/images/broker.png'
                                        : 'assets/images/tenent.png',
                                    width: 500,
                                    height: 50,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                const Padding(
                                  padding: EdgeInsets.only(top: 90),
                                  child: Text(
                                    "SIGN IN",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Color.fromRGBO(18, 94, 81, 1),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 45,
                                    right: 45,
                                  ),
                                  child: TextFormField(
                                    controller: userNameController,
                                    decoration: InputDecoration(
                                      hintText: "Username",
                                      hintStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        fontFamily: 'Poppins',
                                      ),
                                      enabledBorder: const UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFF1FB198),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 45,
                                    right: 45,
                                  ),
                                  child: TextFormField(
                                    controller: passwordController,
                                    obscureText: true,
                                    decoration: const InputDecoration(
                                      hintText: "Password",
                                      hintStyle: TextStyle(fontSize: 14),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFF1FB198),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 18,
                                        right: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: rememberMe,
                                            onChanged: (value) {
                                              setState(() {
                                                rememberMe = value!;
                                              });
                                              log("Remember me: $rememberMe");
                                            },
                                            activeColor: const Color(
                                              0xFF1FB198,
                                            ),
                                          ),
                                          const Text(
                                            "Remember me",
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        if (selectedUserType ==
                                            UserType.broker) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      const ForgotPasswordScreen(), // Broker forgot password screen
                                            ),
                                          );
                                          log(
                                            "Navigated to Broker ForgotPasswordScreen",
                                          );
                                        } else {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      const tenentForgotPasswordScreen(), // Tenant forgot password screen
                                            ),
                                          );
                                          log(
                                            "Navigated to Tenant ForgotPasswordScreen",
                                          );
                                        }
                                      },
                                      child: const Text(
                                        "Forget password?",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: loginUser,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1FB198),
                                    padding: const EdgeInsets.only(
                                      left: 40,
                                      right: 40,
                                      top: 10,
                                      bottom: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    elevation: 6,
                                  ),
                                  child: const Text(
                                    "LOG IN",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("Don't have an account ? "),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const SignUpScreen(),
                                          ),
                                        );
                                        log("Navigated to SignUpScreen");
                                      },
                                      child: const Text(
                                        "SIGN UP",
                                        style: TextStyle(
                                          color: Color.fromRGBO(0, 0, 0, 1),
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color.fromRGBO(
                                            0,
                                            0,
                                            0,
                                            1,
                                          ),
                                          decorationThickness: 1.00,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 150.28,
              width: 121.15,
              top: 196,
              height: 162,
              child: Image.asset('assets/images/SignIn_logo.png', height: 162),
            ),
          ],
        ),
      ),
    );
  }
}
