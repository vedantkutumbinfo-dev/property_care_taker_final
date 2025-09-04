import 'package:flutter/material.dart';

class SettlementBankAccountScreen extends StatefulWidget {
  const SettlementBankAccountScreen({super.key});

  @override
  State<SettlementBankAccountScreen> createState() =>
      _SettlementBankAccountScreenState();
}

class _SettlementBankAccountScreenState
    extends State<SettlementBankAccountScreen> {
  int selectedIndex = 0; // track which account is selected

  final List<Map<String, String>> accounts = [
    {
      "bank": "PAYTM PAYMENT BANK LTD XX2975",
      "holder": "Manish Shelwatkar",
    },
    {
      "bank": "PAYTM PAYMENT BANK LTD XX2975",
      "holder": "Manish Shelwatkar",
    },
    {
      "bank": "PAYTM PAYMENT BANK LTD XX2975",
      "holder": "Manish Shelwatkar",
    },
    {
      "bank": "PAYTM PAYMENT BANK LTD XX2975",
      "holder": "Manish Shelwatkar",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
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
            ),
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
                        border: Border.all(color: const Color(0xFF1FB198), width: 1),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: const Text(
                        "Payments received on QR Code & Links will be settled to the selected account",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),
              
                    const SizedBox(height: 16),
              
                    /// Add new bank account
                    GestureDetector(
                      onTap: () {
                        // handle add new account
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
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F4F1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF1FB198)),
                      ),
                      child: const Text(
                        "Existing Settlement Account",
                        style: TextStyle(fontSize: 10, color: Color(0xFF1FB198)),
                      ),
                    ),
              
                    const SizedBox(height: 16),
              
                    /// Bank accounts list
                    Expanded(
                      child: ListView.separated(
                        itemCount: accounts.length,
                        separatorBuilder: (_, __) =>
                            const Divider(color: Colors.grey, height: 1),
                        itemBuilder: (context, index) {
                          final account = accounts[index];
                          final isSelected = selectedIndex == index;
              
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  /// Radio
                                  Radio<int>(
                                    value: index,
                                    groupValue: selectedIndex,
                                    activeColor: const Color(0xFF1FB198),
                                    onChanged: (val) {
                                      setState(() => selectedIndex = val!);
                                    },
                                  ),
              
                                  /// Bank Name + Tag
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            account["bank"] ?? "",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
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
              
                                  /// Paytm logo
                                  Image.asset(
                                    "assets/images/paytmIcon.png",
                                    width: 40,
                                    height: 20,
                                    fit: BoxFit.contain,
                                  ),
              
                                  const SizedBox(width: 5),
              
                                  /// Delete icon
                                  Image.asset(
                                    "assets/images/crossIcon.png",
                                    width: 40,
                                    height: 20,
                                  ),
                                ],
                              ),
              
                              /// Account holder below
                              Padding(
                                padding: const EdgeInsets.only(left: 55), // align under bank
                                child: Text(
                                  "Account Holder Name: ${account["holder"]}",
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
    );
  }
}
