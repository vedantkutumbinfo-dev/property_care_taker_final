import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenantFinal_screen.dart';
import 'dart:developer';

import 'package:property_care_taker/Dashboard/HouseScreens/HouseFinalscreen.dart';
class HousetenantsuccessScreen extends StatelessWidget {
  final String propertyId;
  final String tenantId;
  final String tenantName;
  final Map<String, dynamic> flatData;
  const HousetenantsuccessScreen({
  super.key,
  required this.tenantId,
  required this.tenantName,
  required this.propertyId,
  required this.flatData,
});

  @override
  Widget build(BuildContext context) {
    log("🔥 Received flatData in TenentSuccessScreen:");
    log(flatData.toString());
    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E), 
      body: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 32,right: 31,top: 283,bottom: 282),
          child: Container(
            width: 367,
            height: 367,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //SizedBox(height: 56,),
                // Checkmark Icon
                Padding(
                  padding:  EdgeInsets.only(top: 35),
                  child: Container(
                    height: 84,
                    width: 84 ,
                    padding:  EdgeInsets.all(12),
                    decoration:  BoxDecoration(
                      color: Color.fromRGBO(222, 250, 246, 1),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      child: const Icon(
                        Icons.thumb_up,
                        color: Color.fromRGBO(31, 177, 152, 1),
                        size: 55,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
          
                // Title Text
                const Text(
                  'Tenant Added Successful',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    color: Color.fromRGBO(31, 177, 152,1),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 11),
          
                // Done Button
                SizedBox(
                  width: 120,
                  height: 41,
                  child: ElevatedButton(
                    onPressed: () {
                      
                    Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                  (context) => HouseTenentFinalScreen(
                                    propertyId: propertyId,
                                    tenantId: tenantId, flatData: flatData,
                                    ),
                                  ),
                                  );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(31, 177, 152, 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      elevation: 4,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: const Text(
                      'DONE',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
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
