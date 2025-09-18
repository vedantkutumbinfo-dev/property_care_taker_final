import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/home_Screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
import 'package:provider/provider.dart';

class HouseDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> HouseData;

  const HouseDetailsScreen({super.key, required this.HouseData});

  Widget buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label text (left-aligned)
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          //const SizedBox(width: 40,),

          // Colon aligned at fixed position
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),

          // Value (flexible width)
          Expanded(
            flex: 5,
            child: Text(
              value ?? '',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          HouseData['name'] ?? 'House Details',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1FB198),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
                context.read<PropertyProvider>().addProperty(HouseData);
                Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: const Center(
                child: Text(
                  "House Details",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(31, 177, 152, 1),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                const Divider(thickness: 1.5),
                Container(
                  width: 97, // Width of the green patch
                  height: 2, // Height of the green patch
                  color: Color.fromRGBO(31, 177, 152, 1),
                ),
              ],
            ),
            const SizedBox(height: 20,),
            Container(
              width: 430,
              color: Color.fromRGBO(31, 177, 152, 1),
              child: Padding(
                padding: const EdgeInsets.only(left: 30),
                child: const Text(
                  "House Details",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            buildDetailRow("Name", HouseData['name']),
            buildDetailRow("Wing", HouseData['wing']),
            buildDetailRow("Type of Flat", HouseData['flatType']),
            buildDetailRow("Flat Number", HouseData['flatNumber']),
            buildDetailRow("Address", HouseData['address']),

            const SizedBox(height: 20),

            Container(
              width: 430,
              color: Color.fromRGBO(31, 177, 152, 1),
              child: Padding(
                padding: const EdgeInsets.only(left: 30),
                child: const Text(
                  "Owner Details",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            buildDetailRow("Name", HouseData['ownerName']),
            buildDetailRow("Mobile Number", HouseData['mobile']),
            buildDetailRow("Alternate Number",HouseData['alternateMobile']),
            buildDetailRow("Email Id", HouseData['email']),
            buildDetailRow("Address", HouseData['ownerAddress']),

            const SizedBox(height: 30),
            const SizedBox(height: 45),

            // Image at the bottom
            Center(
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 470,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
