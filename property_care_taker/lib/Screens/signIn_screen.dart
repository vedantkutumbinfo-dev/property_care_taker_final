import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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

class _SignInScreenState extends State<SignInScreen> {
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = false;
  int selectedTab = 0;

  Future<void> loginUser() async {
    final String backendUrl =
        selectedTab == 0
            ? 'https://pct-backend-production-c6ed.up.railway.app/api/broker/login'
            : 'https://pct-backend-production-c6ed.up.railway.app/api/tenent/login';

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
        if (selectedTab == 0) {
          final String token = responseData['token'] ?? '';
          await prefs.setString('token', token);
        } else {
          // Tenant login – no token is given
          await prefs.setString(
            'token',
            '',
          ); // store empty token or handle accordingly
        }

        if (response.statusCode == 200 && responseData['success'] == true) {
          final prefs = await SharedPreferences.getInstance();

          if (selectedTab == 0) {
            // Broker login with token
            final String token = responseData['token'] ?? '';
            final broker = responseData['data'];
            await prefs.setString('token', token);
            await UserPreferences.saveUserData(
              id: broker['_id'] ?? '',
              token: token,
              name: broker['name'] ?? '',
              email: broker['email'] ?? '',
              mobileNumber: broker['mobileNumber'] ?? '',
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => HomeScreen()),
            );
          } else {
            // Tenant login (no token from backend)
            final tenantData = responseData['data'];
            final tenantId = tenantData['tenantId'] ?? tenantData['_id'] ?? '';
            await prefs.setString('token', ''); // store empty token
            await UserPreferences.saveUserData(
              id: tenantId,
              token: '',
              name: userNameController.text.trim(),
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
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Login failed')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Ellipse 1
            Positioned(
              top: -70,
              left: 0,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x4D1FB198),
                ),
              ),
            ),
            // Ellipse 2
            Positioned(
              top: 0,
              left: -100,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x4D1FB198),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 50),

                    // Logo + Title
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

                    // Card Container
                    Padding(
                      padding: const EdgeInsets.only(left: 30,right: 30),
                      child: SizedBox(
                        width: 370,
                        height: 495,
                      
                        // top: 216,
                        // left: 30,
                        child: Container(
                          // margin: const EdgeInsets.symmetric(
                          //   horizontal: 24,
                          //   vertical: 12.9,
                          // ),
                          // padding: const EdgeInsets.symmetric(
                          //   horizontal: 20,
                          //   vertical: 20,
                          //   // top: 10,
                          //   // bottom: 10,
                          // ),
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
                                // Tab Bar: Broker / Tenant (static in this mock)
                                // Row(
                                //   mainAxisAlignment:
                                //       MainAxisAlignment.spaceAround,
                                //   children: [
                                //     GestureDetector(
                                //       onTap: () {
                                //         setState(() {
                                //           selectedTab = 0;
                                //         });
                                //       },
                                //       child: Text(
                                //         'BROKER',
                                //         style: TextStyle(
                                //           fontWeight: FontWeight.w500,
                                //           fontSize: 12,
                                //           fontFamily: 'Poppins',
                                //           color:
                                //               selectedTab == 0
                                //                   ? Color(0xFF1E3D3D)
                                //                   : Colors.grey,
                                //         ),
                                //       ),
                                //     ),
                                //     GestureDetector(
                                //       onTap: () {
                                //         setState(() {
                                //           selectedTab = 1;
                                //         });
                                //       },
                                //       child: Text(
                                //         'TENANT',
                                //         style: TextStyle(
                                //           fontWeight: FontWeight.w500,
                                //           fontSize: 12,
                                //           fontFamily: 'Poppins',
                                //           color:
                                //               selectedTab == 1
                                //                   ? Color.fromRGBO(255, 61, 0, 1)
                                //                   : Colors.grey,
                                //         ),
                                //       ),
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
                      
                                const SizedBox(height: 7),
                                //const SizedBox(height: 29),
                      
                                Padding(
                                  padding: const EdgeInsets.only(top: 90),
                                  child: const Text(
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
                      
                                // Username
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 45,
                                    right: 45,
                                  ),
                                  child: TextFormField(
                                    controller: userNameController,
                                    decoration: InputDecoration(
                                      hintText:
                                          selectedTab == 0
                                              ? "Broker Username"
                                              : "Tenant Username",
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
                      
                                // Password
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
                      
                                // Remember me & Forgot password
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
                                            },
                                            activeColor: Color(0xFF1FB198),
                                            //visualDensity: VisualDensity.compact,
                                          ),
                                          const Text(
                                            "Remember me",
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 0.1),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const ForgotPasswordScreen(),
                                          ),
                                        );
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
                      
                                // Login Button
                                ElevatedButton(
                                  onPressed: loginUser,
                                  // () {
                                  //     Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder:
                                  //         (context) => const HomeScreen(),
                                  //   ),
                                  // );
                                  // },
                                  //  () {
                                  //     Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder:
                                  //         (context) => const TenantHomePageScreen (tenantId: '',),
                                  //   ),
                                  // );
                                  //   },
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
                      
                                // Sign up redirect
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("Don't have an account ? "),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => SignUpScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "SIGN UP",
                                        style: TextStyle(
                                          color: Color.fromRGBO(0, 0, 0, 1),
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color.fromRGBO(0,0,0,1,),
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
              top: 196  ,
              height: 162,
              child: Image.asset('assets/images/SignIn_logo.png', height: 162),
            ),
          ],
        ),
      ),
    );
  }
}
