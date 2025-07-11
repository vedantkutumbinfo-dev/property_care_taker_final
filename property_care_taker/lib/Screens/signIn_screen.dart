import 'package:flutter/material.dart';
import 'package:property_care_taker/Screens/forgetPassword.dart.dart';
import 'package:property_care_taker/Screens/signUp_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool rememberMe = false;
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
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
            child: Column(
              children: [
                const SizedBox(height: 60),

                // Logo + Title
                Positioned(
                  width: 203,
                  height: 105,
                  top: 90,
                  left: 113,
                  child: Column(
                    children: [
                      Image.asset('assets/images/splash_logo.png', height: 65),
                      const SizedBox(height: 8),
                      const Text(
                        "Property Care Taker",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E3D3D),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Card Container
                Positioned(
                  width: 370,
                  height: 478,
                  top: 216,
                  left: 30,

                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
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
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Tab Bar: Broker / Tenant (static in this mock)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 0;
                                  });
                                },
                                child: Text(
                                  'BROKER',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    color:
                                        selectedTab == 0
                                            ? Color(0xFF1E3D3D)
                                            : Colors.grey,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 1;
                                  });
                                },
                                child: Text(
                                  'TENANT',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    color:
                                        selectedTab == 1
                                            ? Color.fromRGBO(255, 61, 0, 1)
                                            : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // const SizedBox(height: 24),

                          // Illustration
                          

                          const SizedBox(height: 12),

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

                          const SizedBox(height: 14),

                          // Username
                          Padding(
                            padding: const EdgeInsets.only(left: 58, right: 58),
                            child: TextFormField(
                              decoration: const InputDecoration(
                                hintText: "Username",
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Poppins',
                                ),
                                enabledBorder: UnderlineInputBorder(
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
                            padding: const EdgeInsets.only(left: 58, right: 58),
                            child: TextFormField(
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

                          const SizedBox(height: 10),

                          // Remember me & Forgot password
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: rememberMe,
                                    onChanged: (value) {
                                      setState(() {
                                        rememberMe = value!;
                                      });
                                    },
                                    activeColor: Color(0xFF1FB198),
                                  ),
                                  const Text("Remember me"),
                                ],
                              ),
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
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Login Button
                          ElevatedButton(
                            onPressed: () {},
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

                          const SizedBox(height: 16),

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
                                    decorationColor: Color.fromRGBO(0, 0, 0, 1),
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
              ],
            ),
          ),
          Positioned(
            left: 154.28,
            width: 121.15,
            top: 205,
            height: 162,
            child: Image.asset(
                              'assets/images/SignIn_logo.png',
                              height: 162,
                            ),
          ),
        ],
      ),
    );
  }
}
