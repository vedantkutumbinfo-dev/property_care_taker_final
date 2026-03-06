import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:property_care_taker/Screens/signIn_screen.dart';

class RegistrationSuccessScreen extends StatelessWidget {
  final String name;

  const RegistrationSuccessScreen({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            width: 1.sw,
            constraints: BoxConstraints(maxWidth: 380.w),
            padding: EdgeInsets.symmetric(
              horizontal: 24.w,
              vertical: 28.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Success Icon
                Container(
                  height: 84.h,
                  width: 84.w,
                  padding: EdgeInsets.all(12.w),
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(222, 250, 246, 1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: const Color.fromRGBO(31, 177, 152, 1),
                    size: 55.sp,
                  ),
                ),

                SizedBox(height: 24.h),

                /// Title
                Text(
                  'Registration Successful',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color.fromRGBO(31, 177, 152, 1),
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 12.h),

                /// Subtitle
                Text(
                  'Your account is created successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.black54,
                    fontFamily: 'Poppins',
                  ),
                ),

                SizedBox(height: 36.h),

                /// Done Button
                SizedBox(
                  width: 140.w,
                  height: 42.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SignInScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color.fromRGBO(31, 177, 152, 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11.r),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      'DONE',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
