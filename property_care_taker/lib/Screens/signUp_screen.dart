import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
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
  bool rememberMe = false;
  int selectedTab = 0; // 0 = Broker, 1 = Tenant

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController address1Controller = TextEditingController();
  final TextEditingController address2Controller = TextEditingController();



  // final String brokerURL =
  //     'https://pct-backend-production-e752.up.railway.app/api/broker/register';
  // final String tenantURL =
  //     'https://pct-backend-production-e752.up.railway.app/api/tenent/register';

  Future<void> registerUser() async {
    // For Broker: check password match
    if (selectedTab == 0 &&
        passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    // Centralized URLs
    final url = selectedTab == 0 ? ApiConstants.brokerRegister : ApiConstants.tenantRegister;


    // Build body depending on type
    final Map<String, dynamic> body = selectedTab == 0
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

    try {
      log("Sending POST request to: $url");
      log("Request body: ${jsonEncode(body)}");

      final response = await http.post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      log('Response status: ${response.statusCode}');
      log('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        final String userId = responseData['data']['_id'];
        final name = responseData['data']['name'] ?? '';
        final email = responseData['data']['email'] ?? '';
        final mobile = responseData['data']['mobileNumber'] ?? '';

        await UserPreferences.saveUserData(
          userId: userId,
          token: '',
          name: name,
          email: email,
          mobileNumber: mobile,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RegistrationSuccessScreen(name: name),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Registration failed')),
        );
      }
    } on http.ClientException catch (e) {
      log("ClientException: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network issue (ClientException)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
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
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 55),
                  Column(
                    children: [
                      Image.asset('assets/images/splash_logo.png', height: 65),
                      const SizedBox(height: 8),
                      const Text(
                        "Property Care Taker",
                        style: TextStyle(
                          fontSize: 18  ,
                          fontWeight: FontWeight.w600,
                          color: Color.fromRGBO(18, 94, 81, 1),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 370,
                    height: 665,
                    // padding:
                    //     const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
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
                        // Tab Switch
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                        //   children: [
                        //     GestureDetector(
                        //       onTap: () {
                        //         setState(() {
                        //           selectedTab = 0;
                        //         });
                        //       },
                        //       child: Image.asset('assets/images/broker.png'),
                        //     ),
                        //     GestureDetector(
                        //       onTap: () {
                        //         setState(() {
                        //           selectedTab = 1;
                        //         });
                        //       },
                        //       child: Image.asset('assets/images/broker.png'),
                        //     ),
                        //   ],
                        // ),

                        GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedTab =
                                          selectedTab == 0
                                              ? 1
                                              : 0; // Toggle between 0 and 1
                                    });
                                  },
                                  child: Image.asset(
                                    selectedTab == 0
                                        ? 'assets/images/broker.png'
                                        : 'assets/images/tenent.png',
                                    width: 500,
                                    height: 50,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                        const SizedBox(height: 33),
                        const Text(
                          "SIGN UP",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: Color.fromRGBO(18, 94, 81, 1),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Name Field
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 58.0),
                          child: TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              hintText: selectedTab == 0
                                  ? "Broker Full Name"
                                  : "Tenant Full Name",
                              hintStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Poppins'),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mobile Field
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 58.0),
                          child: TextFormField(
                            controller: mobileController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: "Mobile Number",
                              hintStyle: TextStyle(fontSize: 14),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Email Field
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 58.0),
                          child: TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: "Email Id",
                              hintStyle: TextStyle(fontSize: 14),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Address fields (Only for Tenant)
                        if (selectedTab == 1) ...[
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              obscureText: true,
                              controller: passwordController,
                              decoration: const InputDecoration(
                                hintText: "Password",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              obscureText: true,
                              controller: confirmPasswordController,
                              decoration: const InputDecoration(
                                hintText: "Confirm Password",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              controller: address1Controller,
                              decoration: const InputDecoration(
                                hintText: "Address 1",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              controller: address2Controller,
                              decoration: const InputDecoration(
                                hintText: "Address 2",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                        ],

                        // Password (Only for Broker)
                        if (selectedTab == 0) ...[
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                hintText: "Password",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 58.0),
                            child: TextFormField(
                              controller: confirmPasswordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                hintText: "Confirm Password",
                                hintStyle: TextStyle(fontSize: 14),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Color(0xFF1FB198)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 55),
                        ],

                        // Submit Button
                        ElevatedButton(
                          onPressed: registerUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1FB198),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 6,
                          ),
                          child: const Text(
                            "CREATE ACCOUNT",
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Sign in redirect
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account ? "),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const SignInScreen()),
                                );
                              },
                              child: const Text(
                                "SIGN IN",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  decorationColor:
                                      Color.fromRGBO(0, 0, 0, 1),
                                  decorationThickness: 1.00,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
