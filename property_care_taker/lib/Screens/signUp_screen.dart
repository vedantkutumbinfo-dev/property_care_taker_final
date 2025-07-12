import 'package:flutter/material.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool rememberMe = false;
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          // Background Circles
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

                  // Logo + Title
                  Column(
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

                  const SizedBox(height: 20),

                  // Card Container
                  Container(
                    width: 370,
                    height: 616,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 24),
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
                                  color: selectedTab == 0
                                      ? const Color(0xFF1E3D3D)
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
                                  color: selectedTab == 1
                                      ? const Color.fromRGBO(255, 61, 0, 1)
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ],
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

                        // BROKER NAME 
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 34.0),
                          child: TextFormField(
                            decoration: const InputDecoration(
                              hintText: "Broker Full Name",
                              hintStyle: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                fontFamily: 'Poppins',
                              ),
                              enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // MOBILE NO
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 34.0),
                          child: TextFormField(
                            obscureText: false,
                            decoration: const InputDecoration(
                              hintText: "Mobile Number",
                              hintStyle: TextStyle(fontSize: 14),
                              enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),const SizedBox(height: 20),

                        // EMAIL ID
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 34.0),
                          child: TextFormField(
                            obscureText: false,
                            decoration: const InputDecoration(
                              hintText: "Email Id",
                              hintStyle: TextStyle(fontSize: 14),
                              enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Password
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 34.0),
                          child: TextFormField(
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

                        // CONFIRM PASSWORD
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 34.0),
                          child: TextFormField(
                            obscureText: true,
                            decoration: const InputDecoration(
                              hintText: "Confirm password",
                              hintStyle: TextStyle(fontSize: 14),
                              enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Color(0xFF1FB198)),
                              ),
                            ),
                          ),
                        ),




                        const SizedBox(height: 10),

                        // Remember me and Forgot password
                        
                        const SizedBox(height: 20),

                        // Login Button
                        ElevatedButton(
                          onPressed: () {
                            // TODO: Login
                          },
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
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Sign up link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account ? "),
                            GestureDetector(
                              onTap: () {
                                 Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignInScreen(),
                          ),
                        );
                              },
                              child: const Text(
                                "SIGN IN",
                                style: TextStyle(
                                  color: Colors.black,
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

                  const SizedBox(height: 40), // bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
