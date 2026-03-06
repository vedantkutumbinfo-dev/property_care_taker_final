import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  /// 📅 Current phone date
  DateTime selectedDate = DateTime.now();

  /// Format date like "Dec 21"
  String get formattedDate {
    return "${_monthName(selectedDate.month)} ${selectedDate.day}";
  }

  String _monthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }

  /// 📆 Date picker
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: SafeArea(
        bottom: true,

        /// ✅ OVERFLOW FIX IS HERE
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 Overall Payment Summary
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10.w),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Overall Payment Summary",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              "INR 50,00,000",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),

                        /// 📅 DATE BUTTON
                        OutlinedButton(
                          onPressed: () => _pickDate(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.black),
                            minimumSize: Size(100.w, 35.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 5.h,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/images/arrowleft.png',
                                width: 18.w,
                                height: 18.h,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                formattedDate,
                                style: TextStyle(fontSize: 13.sp),
                              ),
                              SizedBox(width: 4.w),
                              Image.asset(
                                'assets/images/arrowright.png',
                                width: 18.w,
                                height: 18.h,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 6.h),

                    /// Progress bar
                    Row(
                      children: [
                        Expanded(
                          flex: 7,
                          child: Container(
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1FB198),
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Container(
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(3.r),
                                bottomRight: Radius.circular(3.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 6.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Rent Paid\nINR 35,00,000",
                          style: TextStyle(
                            color: const Color(0xFF1FB198),
                            fontSize: 12.sp,
                          ),
                        ),
                        Text(
                          "Balance\nINR 15,00,000",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(height: 1.h, color: Colors.black),

              /// Graph
              Container(
                width: double.infinity,
                height: screenHeight * 0.25,
                padding: EdgeInsets.all(8.w),
                color: Colors.white,
                child: Image.asset(
                  "assets/images/homeGraph.png",
                  fit: BoxFit.contain,
                ),
              ),

              Container(height: 1.h, color: Colors.black),

              /// Pie Chart
              Container(
                width: double.infinity,
                height: screenHeight * 0.25,
                padding: EdgeInsets.all(8.w),
                color: Colors.white,
                child: Image.asset(
                  "assets/images/homePieChart.png",
                  fit: BoxFit.contain,
                ),
              ),

              Container(height: 1.h, color: Colors.black),

              /// 🔹 Quick Services
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
                color: Colors.white,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 25.h),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color.fromRGBO(31, 177, 152, 1),
                          width: 1.9,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _quickItem("Share QR", "assets/images/qrcode.png", () {}),
                          _quickItem(
                            "Add Property",
                            "assets/images/properties.png",
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AddPropertyScreen(),
                                ),
                              );
                            },
                          ),
                         /* _quickItem(
                            "Tenant",
                            "assets/images/Tenant.png",
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const TenantsListScreen(),
                                ),
                              );
                            },
                          ),*/
                        ],
                      ),
                    ),

                    Positioned(
                      top: -10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          color: Colors.white,
                          child: const Text(
                            "Quick Services",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color.fromRGBO(18, 94, 81, 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickItem(String label, String iconPath, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          SizedBox(
            width: 39.w,
            height: 39.w,
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Image.asset(iconPath),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color.fromRGBO(83, 83, 83, 1),
            ),
          ),
        ],
      ),
    );
  }
}
