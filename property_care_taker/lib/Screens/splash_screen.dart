import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F4F1),
      body: Stack(
        children: [
          // Ellipse 1
          Positioned(
            top: -70.h,
            left: 0.w,
            child: Container(
              width: 200.w,
              height: 200.h,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x4D1FB198),
              ),
            ),
          ),

          // Ellipse 2
          Positioned(
            top: 0.h,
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
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Image.asset(
                      'assets/images/splash_logo.png',
                      height: 120.h,
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: 32.h),

                    Text(
                      "PROPERTY CARE TAKER",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                        color: const Color(0xFF1E3D3D),
                      ),
                    ),

                    SizedBox(height: 16.h),

                    SizedBox(
                      width: 297.w,
                      child: Text(
                        "Lorem ipsum dolor sit amet consectetur. Eget sit nec et euismod. Consequat urna quam felis interdum quisque. Malesuada adipiscing tristique ut eget sed.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                          height: 1.57,
                          color: Colors.black.withAlpha(222),
                        ),
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Get Started Button
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignInScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15.r),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1FB198),
                              Color(0xFF1FB198),
                            ],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              offset: Offset(0, 4),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          vertical: 10.h,
                        ),
                        child: Text(
                          "GET STARTED",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
