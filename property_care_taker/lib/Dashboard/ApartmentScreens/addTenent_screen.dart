import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/addTenent2_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/flatTenentDetails_screen.dart';

class AddTenantScreen extends StatefulWidget {
  const AddTenantScreen({super.key});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();

  /// Helper for detail row
  static Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Color.fromRGBO(119, 119, 119, 1)),
            ),
          ),
          SizedBox(width: 25,),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

}

class _AddTenantScreenState extends State<AddTenantScreen> {
  @override
  Widget build(BuildContext context) {
    final TextEditingController ownerNameController = TextEditingController();
    final TextEditingController mobileController = TextEditingController();
    final TextEditingController alternateController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController ownerAddressController = TextEditingController();
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color:const Color.fromRGBO(31, 177, 152, 1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          FlatTenentDetailsScreen(),
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),
        
                        // Title (centered)
                        const Text(
                          'ADD TENANT',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
            const SizedBox(height: 8),
        
            /// Tab Indicator (Only one active tab: House)
            Container(
              decoration: const BoxDecoration(
                border: Border(
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          "House",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A187),
                          ),
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const Divider(thickness: 1.5),
                            Container(
                              width: 45, // Width of the green patch
                              height: 2, // Height of the green patch
                              color: Color.fromRGBO(31, 177, 152, 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            /// Flat Details Section
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "FLAT DETAILS",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(18, 94, 81, 1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AddTenantScreen._buildDetailRow("Name", "The Dream House"),
                  AddTenantScreen._buildDetailRow("Wing", "A"),
                  AddTenantScreen._buildDetailRow("Flat Number", "F 103"),
                  AddTenantScreen._buildDetailRow("Type of Flat", "3 BHK"),
                  AddTenantScreen._buildDetailRow("Address","Kamptee , Nagpur",),
                  ],
              ),
            ),
            const SizedBox(height: 40),

            /// Tenant Details Section
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: const Text(
                "TENANT DETAILS",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(18, 94, 81, 1),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 26,right: 26),
              child: Column(
                children: [
                  CustomTextField(
                label: 'Owner Name',
                controller: ownerNameController,
              ),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(
                      label: 'Mobile Number',
                      controller: mobileController,
                    ),),
                      const SizedBox(width: 8),
                      Expanded(child:CustomTextField(
                      label: 'Alternate Number',
                      controller: alternateController,
                    ),),
                    ],
                  ),
                  CustomTextField(
                    label: 'Email Id',
                    controller: emailController,
                    ),
                  CustomTextField(
                    label: 'Address',
                    controller: ownerAddressController,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
        
            /// Save & Next Button
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(39, 55, 77, 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () {
                  // Handle save logic here
                  Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => TenantDocumentsScreen()),
                  );
                },
                child: const Text(
                  "SAVE & NEXT",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const CustomTextField({super.key, required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14, color: Colors.black54),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF1FB198), width: 2),
        ),
      ),
    );
  }
}