import 'package:flutter/material.dart';

class SetpasswordScreen extends StatelessWidget {
  const SetpasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          // Top Background Circles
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
                  const SizedBox(height: 90),
              
                  // Logo and Title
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
              
                  const SizedBox(height: 30),
              
                  // Card
                  Center(
                    child: Container(
                      width: 386,
                      height: 370,
                      margin: const EdgeInsets.symmetric(horizontal: 30,vertical: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.25),
                            blurRadius: 30,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          const Text(
                            "Set Password",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: Color(0xFF1E3D3D),
                            ),
                          ),
                          const SizedBox(height: 16),
              
                          // Mobile Number Field
                          Padding(
                            padding: const EdgeInsets.only(left: 32,right: 32),
                            child: Column(
                              children: [
                                TextFormField(
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    hintText: "New Password",
                                    hintStyle: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Poppins',
                                      color: Color(0xFF707070),
                                    ),
                                    enabledBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF1FB198),
                                      ),
                                    ),
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF1FB198),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                        
                            SizedBox(height:30),
                            
                             TextFormField(
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                hintText: "Re-Enter Password",
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Poppins',
                                  color: Color(0xFF707070),
                                ),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color(0xFF1FB198),
                                  ),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color(0xFF1FB198),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            ],
                            ),
                          ),
              
                          const SizedBox(height: 55),
              
                          // SEND OTP Button
                          ElevatedButton(
                            onPressed: () {
                              //.............//
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1FB198),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 6,
                            ),
                            child: const Text(
                              "CHANGE PASSWORD",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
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
