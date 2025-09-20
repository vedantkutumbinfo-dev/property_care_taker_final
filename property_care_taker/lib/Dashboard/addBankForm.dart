import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BankDetailsFormScreen extends StatefulWidget {
  final Map<String, dynamic>? bankData; // null when adding, not null when editing

  const BankDetailsFormScreen({super.key, this.bankData});

  @override
  State<BankDetailsFormScreen> createState() => _BankDetailsFormScreenState();
}

class _BankDetailsFormScreenState extends State<BankDetailsFormScreen> {
  // Controllers
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController holderNameController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController reAccountNumberController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController branchController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  String? bankId; // To track edit mode

  @override
  void initState() {
    super.initState();

    // If editing, pre-fill fields
    if (widget.bankData != null) {
      final data = widget.bankData!;
      bankId = data["_id"]; // MongoDB _id assumed
      bankNameController.text = data["bankName"] ?? "";
      holderNameController.text = data["accountHolderName"] ?? "";
      accountNumberController.text = data["accountNumber"] ?? "";
      reAccountNumberController.text = data["accountNumber"] ?? "";
      ifscController.text = data["ifscCode"] ?? "";
      branchController.text = data["branch"] ?? "";
      cityController.text = data["city"] ?? "";
    }
  }

  Future<void> saveBankDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId');

    if (token == null || userId == null) {
    log("No token or userId found");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Authentication missing. Please login again.")),
    );
    return;
  }

    if (accountNumberController.text != reAccountNumberController.text) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account numbers do not match")),
    );
    return;
  }


    try {
      final requestBody = {
        "userId": userId,
        "bankName": bankNameController.text,
        "accountHolderName": holderNameController.text,
        "accountNumber": accountNumberController.text,
        "ifscCode": ifscController.text,
        "branch": branchController.text,
        "city": cityController.text,
      };

      
      // Select API depending on Add vs Edit
      final url = bankId == null
          ? "https://pct-backend-production-3ff6.up.railway.app/api/bank/add-bank"
          : "https://pct-backend-production-3ff6.up.railway.app/api/bank/edit-bank";

      if (bankId != null) {
        requestBody["id"] = bankId!; // Add id for edit
      }

      log("API: $url");
      log("Request: $requestBody");

      final response = bankId == null
    ? await http.post( // Add bank → POST
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode(requestBody),
      )
    : await http.put( // Edit bank → PUT
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
        body: jsonEncode(requestBody),
      );


      log("Response: ${response.statusCode} | ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(bankId == null
                ? "Bank added successfully"
                : "Bank updated successfully"),
          ),
        );
        Navigator.pop(context, true); // return true to refresh parent screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Something went wrong")),
        );
      }
    } catch (e) {
      log("Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exception: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: const Color.fromRGBO(31, 177, 152, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back,
                          size: 30, color: Colors.white),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      bankId == null ? "BANK DETAILS" : "EDIT BANK DETAILS",
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.teal),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 4,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          "Payments received on QR Code & Links will be settled to the selected account",
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        "Bank Details",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _buildTextField("Bank Name", bankNameController),
                      _buildTextField("Account Holder Name", holderNameController),
                      _buildTextField("Account Number", accountNumberController, keyboardType: TextInputType.number),
                      _buildTextField("Re-Enter Account Number", reAccountNumberController, keyboardType: TextInputType.number),
                      _buildTextField("IFSC Code", ifscController),
                      _buildTextField("Branch", branchController),
                      _buildTextField("City", cityController),

                      const SizedBox(height: 30),

                      Center(
                        child: ElevatedButton(
                          onPressed: saveBankDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 50, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                          child: Text(
                            bankId == null ? "Save" : "Save",
                            style: const TextStyle(
                                fontSize: 16, color: Colors.white),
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
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              labelText: label,
              border: InputBorder.none,
            ),
          ),
          const Divider(thickness: 1,
          color: Color.fromRGBO(31, 177, 152, 1),),
        ],
      ),
    );
  }
}
