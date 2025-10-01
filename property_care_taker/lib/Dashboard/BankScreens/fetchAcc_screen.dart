import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/BankScreens/addBankForm.dart';
import 'package:property_care_taker/Dashboard/BankScreens/bankDetails_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettlementBankAccountScreen extends StatefulWidget {
  const SettlementBankAccountScreen({super.key});

  @override
  State<SettlementBankAccountScreen> createState() =>
      _SettlementBankAccountScreenState();
}

class _SettlementBankAccountScreenState
    extends State<SettlementBankAccountScreen> {
  int selectedIndex = 0; // track which account is selected
  List<Map<String, dynamic>> accounts = []; // fetched accounts list
  bool isLoading = true;

  // final String fetchUrl =
  //     "https://pct-backend-production-3ff6.up.railway.app/api/bank/fetch-all";

  @override
  void initState() {
    super.initState();
    fetchBankAccounts();
  }

  Future<void> fetchBankAccounts() async {
  final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId'); // saved userId

    log("Token: $token");
    log("UserId: $userId");

    if (token == null || userId == null) {
      log("Missing token or userId");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Authentication missing. Please login again.")),
    );
    setState(() => isLoading = false);
    return;
  }

  final String fetchUrl =
      "https://pct-backend-production-e752.up.railway.app/api/bank/fetch-all";

  try {
    log("Fetching bank accounts for userId: $userId");

    final response = await http.post(
      Uri.parse(fetchUrl),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
        "x-access-token": token,
      },
      body: jsonEncode({
        "userId": userId,
        }), // pass userId in body
    );

    log("Status Code: ${response.statusCode}");
    log("Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true && data["data"] != null) {
        setState(() {
          accounts = List<Map<String, dynamic>>.from(data["data"]);
          isLoading = false;
        });
        log("Accounts fetched: ${accounts.length}");
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Failed to fetch banks")),
        );
      }
    } else {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${response.body}")),
      );
    }
  } catch (e) {
    log("Exception while fetching banks: $e");
    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Exception: $e")),
    );
  }
}



  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true, // allow back gesture / back button
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (accounts.isNotEmpty) {
            final selectedAccount = accounts[selectedIndex];
            Navigator.pop(context, selectedAccount);
          } else {
            Navigator.pop(context, null);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              /// Header
              Container(
                color: const Color.fromRGBO(31, 177, 152, 1),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          if (accounts.isNotEmpty) {
                            final selectedAccount = accounts[selectedIndex];
                            Navigator.pop(context, selectedAccount);
                          } else {
                            Navigator.pop(context, null);
                          }
                        },
                        child: const Icon(
                          Icons.arrow_back,
                          size: 30,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'SETTLEMENT BANK ACCOUNT',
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

              /// Body
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      /// Info Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color(0xFF1FB198), width: 1),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: const Text(
                          "Payments received on QR Code & Links will be settled to the selected account",
                          style:
                              TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// Add new bank account
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BankDetailsFormScreen(),
                            ),
                          );
                          fetchBankAccounts(); // refresh after adding
                        },
                        child: Row(
                          children: const [
                            Icon(Icons.add, color: Color(0xFF1FB198)),
                            SizedBox(width: 6),
                            Text(
                              "Add New Bank Account",
                              style: TextStyle(
                                color: Color(0xFF1FB198),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F4F1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFF1FB198)),
                        ),
                        child: const Text(
                          "Existing Settlement Account",
                          style: TextStyle(
                              fontSize: 10, color: Color(0xFF1FB198)),
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// Bank accounts list
                      Expanded(
                        child: isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : accounts.isEmpty
                                ? const Center(
                                    child: Text("No bank accounts found."),
                                  )
                                : ListView.separated(
                                    itemCount: accounts.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(color: Colors.grey, height: 1),
                                    itemBuilder: (context, index) {
                                      final account = accounts[index];
                                      final isSelected = selectedIndex == index;
                                      final bankId = account["_id"];

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              /// Radio
                                              Radio<int>(
                                                value: index,
                                                groupValue: selectedIndex,
                                                activeColor:
                                                    const Color(0xFF1FB198),
                                                onChanged: (val) {
                                                  setState(() =>
                                                      selectedIndex = val!);
                                                },
                                              ),

                                              /// Bank Name
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        "${account["bankName"]} (****${account["accountNumber"].toString().substring(account["accountNumber"].length - 4)})",
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ),
                                                    if (isSelected) ...[
                                                      const SizedBox(width: 8),
                                                    ],
                                                  ],
                                                ),
                                              ),

                                              /// Paytm logo as a button
                                              IconButton(
                                                icon: Image.asset(
                                                  "assets/images/paytmIcon.png",
                                                  width: 40,
                                                  height: 20,
                                                  fit: BoxFit.contain,
                                                ),
                                                onPressed: () {
                                                  log("Tapped Paytm logo for bankId: $bankId");
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          BankDetailsScreen(
                                                        bankId: bankId,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),

                                              const SizedBox(width: 5),

                                              /// Delete icon as a button
                                              IconButton(
                                                icon: Image.asset(
                                                  "assets/images/crossIcon.png",
                                                  width: 40,
                                                  height: 20,
                                                ),
                                                onPressed: () async {
                                                  final prefs =
                                                      await SharedPreferences
                                                          .getInstance();
                                                  final token =
                                                      prefs.getString('token');

                                                  if (token == null) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                            "Authentication token missing"),
                                                      ),
                                                    );
                                                    return;
                                                  }

                                                  if (bankId == null) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                            "Bank ID missing"),
                                                      ),
                                                    );
                                                    return;
                                                  }

                                                  final deleteUrl =
                                                      "https://pct-backend-production-3ff6.up.railway.app/api/bank/remove-bank?id=$bankId";

                                                  try {
                                                    final response =
                                                        await http.delete(
                                                      Uri.parse(deleteUrl),
                                                      headers: {
                                                        "Content-Type":
                                                            "application/json",
                                                        "Authorization":
                                                            "Bearer $token",
                                                        "x-access-token":
                                                            token,
                                                      },
                                                    );

                                                    log("DELETE $deleteUrl");
                                                    log("Response Code: ${response.statusCode}");
                                                    log("Response Body: ${response.body}");

                                                    if (response.statusCode ==
                                                        200) {
                                                      final data =
                                                          jsonDecode(
                                                              response.body);
                                                      if (data["success"] ==
                                                          true) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                                "Bank removed successfully"),
                                                          ),
                                                        );
                                                        fetchBankAccounts(); // refresh after deletion
                                                      } else {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              data["message"] ??
                                                                  "Failed to remove bank",
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } else {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            "Error: ${response.body}",
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  } catch (e) {
                                                    log("Exception while deleting bank: $e");
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            "Exception: $e"),
                                                      ),
                                                    );
                                                  }
                                                },
                                              ),
                                            ],
                                          ),

                                          /// Account holder below
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 55,
                                            ),
                                            child: Text(
                                              "Account Holder Name: ${account["accholderName"]}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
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
    );
  }
}
