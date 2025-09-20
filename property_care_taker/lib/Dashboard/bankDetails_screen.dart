import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/addBankForm.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BankDetailsScreen extends StatefulWidget {
  final String bankId; // pass the bank ID when navigating

  const BankDetailsScreen({super.key, required this.bankId});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  Map<String, dynamic>? bankData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    log("initState -> Fetching bank details for ID: ${widget.bankId}");
    fetchBankDetails();
  }

  Future<void> fetchBankDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null) {
        log("No token found in SharedPreferences");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login token missing")),
        );
        return;
      }

      final url =
          "https://pct-backend-production-3ff6.up.railway.app/api/bank/fetch-bank-id?id=${widget.bankId}";

      log("Sending GET request to: $url");
      log("Request Headers: {Authorization: Bearer $token}");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "x-access-token": token,
        },
      );

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse["success"] == true) {
        setState(() {
          bankData = jsonResponse["data"];
          isLoading = false;
        });
        log("Bank data fetched successfully: $bankData");
      } else {
        setState(() => isLoading = false);
        log("Failed to fetch bank data: ${jsonResponse["message"]}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonResponse["message"] ?? "Error fetching bank")),
        );
      }
    } catch (e) {
      log("Exception while fetching bank: $e");
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exception: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    log("Building BankDetailsScreen | isLoading: $isLoading | bankData: ${bankData != null}");
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color: const Color.fromRGBO(31, 177, 152, 1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // In the header back arrow
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context, false); // return false when user just goes back
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Title (centered)
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            'BANK DETAILS',
                            style: TextStyle(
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
            ),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : bankData == null
                    ? const Center(child: Text("No bank details found"))
                    : Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Colors.teal, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// Payments header
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Payments",
                                      style: TextStyle(
                                          fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  log(
                                    "Change button tapped -> Navigating to edit form with data: $bankData",
                                  );
                                  final updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => BankDetailsFormScreen(bankData:bankData),
                                    ),
                                  );

                                  if (updated == true) {
                                    log(
                                      "Returned from edit screen -> refreshing bank details",
                                    );
                                    fetchBankDetails(); // refresh after edit
                                  }
                                },
                                child: const Text("Change"),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          /// Bank Logo + Bank Name
                          Row(
                            children: [
                              Image.asset(
                                "assets/images/paytmIcon.png",
                                height: 24,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "${bankData!["bankName"] ?? "Unknown Bank"}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          /// Bank details
                          buildBankDetail(
                            "Bank Name",
                            bankData!["bankName"] ?? "",
                          ),
                          buildBankDetail(
                            "Account Holder Name",
                            bankData!["accountHolderName"] ?? "",
                          ),
                          buildBankDetail(
                            "Account Number",
                            bankData!["accountNumber"] ?? "",
                          ),
                          buildBankDetail(
                            "IFSC Code",
                            bankData!["ifscCode"] ?? "",
                          ),
                          buildBankDetail("Branch", bankData!["branch"] ?? ""),
                          buildBankDetail("City", bankData!["city"] ?? ""),

                          const SizedBox(height: 16),

                          /// Settlement Info
                          Row(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet,
                                size: 28,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      "Payment Settlement",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Instant Settlement - Payments settle instantly into your bank account",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
            
                                const Center(
                                  child: Text(
                                    "You will receive SMS Shortly",
                                    style:
                                        TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                )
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

  /// Helper widget for details row
  Widget buildBankDetail(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 150,
              child: Text(title,
                  style: const TextStyle(color: Colors.black54))),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }
}
