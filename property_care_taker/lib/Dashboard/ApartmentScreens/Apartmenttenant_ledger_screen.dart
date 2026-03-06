import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TenantLedgerScreen extends StatefulWidget {
  final String tenantId;

  const TenantLedgerScreen({super.key, required this.tenantId});

  @override
  State<TenantLedgerScreen> createState() => _TenantLedgerScreenState();
}

class _TenantLedgerScreenState extends State<TenantLedgerScreen> {
  List ledgerList = [];
  bool isLoading = true;
  int selectedYear = DateTime.now().year;

  void handleLedgerAction(String action, Map item) {
    log("Selected action: $action for ledgerId: ${item["ledgerId"]}");

    if (action == "Due") {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Marked as Due")));
    }

    if (action == "Transferred") {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Payment raised by tenant")));
    }

    if (action == "Paid") {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Payment received")));
    }

    // Later you can call API here
  }

  @override
  void initState() {
    super.initState();
    fetchLedger();
  }

  // ================= FETCH LEDGER =================

  Future<void> fetchLedger() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";

      final url = Uri.parse(
        "${ApiConstants.baseUrl}/ledger/fetch-broker-ledger?year=$selectedYear",
      );

      log("Ledger API => $url");

      final response = await http.get(url, headers: {"x-access-token": token});
      log("RAW LEDGER RESPONSE => ${response.body}");
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        setState(() {
          ledgerList =
              body["data"]
                  .where((item) => item["tenentId"] == widget.tenantId)
                  .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("Ledger error => $e");
      setState(() => isLoading = false);
    }
  }

  // ================= MONTH NAME =================

  String getMonthName(int month) {
    const months = [
      "",
      "Jan",
      "Feb",
      "March",
      "April",
      "May",
      "June",
      "July",
      "Aug",
      "Sept",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month];
  }

  // ================= HEADER =================

 Widget ledgerHeader() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    color: const Color(0xFF1FB198),
    child: const Row(
      children: [
        Expanded(
          flex: 2,
          child: Text("Month", style: TextStyle(color: Colors.white)),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "Due",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "Payment",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "Balance",
            textAlign: TextAlign.end,
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

  Widget ledgerRow(Map item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Row(
        children: [
          /// MONTH
          Expanded(
            flex: 2,
            child: Text(
              getMonthName(item["month"]),
              style: const TextStyle(fontSize: 14),
            ),
          ),

          /// DUE
          Expanded(
            flex: 2,
            child: Text(
              item["balanceDue"].toString(),
              textAlign: TextAlign.center,
            ),
          ),

          /// PAYMENT
          Expanded(
            flex: 2,
            child: Text(
              item["receivedAmount"].toString(),
              textAlign: TextAlign.center,
            ),
          ),

          /// BALANCE + MENU
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item["balanceDue"].toString(),
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),

                SizedBox(
                  width: 36, // fixed space for icon
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) {
                      handleLedgerAction(value, item);
                    },
                    itemBuilder:
                        (context) => const [
                          PopupMenuItem(
                            value: "Due",
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text("Due"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: "Transferred",
                            child: Row(
                              children: [
                                Icon(Icons.upload, color: Colors.orange),
                                SizedBox(width: 8),
                                Text("Payment raised by tenant"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: "Paid",
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Text("Received"),
                              ],
                            ),
                          ),
                        ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        const SizedBox(height: 12),

        // YEAR SELECTOR
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Color(0xFF1FB198)),
              onPressed: () {
                setState(() => selectedYear--);
                fetchLedger();
              },
            ),
            Text(
              "$selectedYear - ${selectedYear + 1}",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1FB198),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Color(0xFF1FB198)),
              onPressed: () {
                setState(() => selectedYear++);
                fetchLedger();
              },
            ),
          ],
        ),

        const SizedBox(height: 10),

        ledgerHeader(),

        Expanded(
          child:
              ledgerList.isEmpty
                  ? const Center(child: Text("No ledger data"))
                  : ListView.builder(
                    itemCount: ledgerList.length,
                    itemBuilder: (context, index) {
                      return ledgerRow(ledgerList[index]);
                    },
                  ),
        ),
      ],
    );
  }
}
