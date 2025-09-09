import 'package:flutter/material.dart';
class LedgerListScreen extends StatefulWidget {
  const LedgerListScreen({super.key});

  @override
  State<LedgerListScreen> createState() => _LedgerListScreenState();
}

class _LedgerListScreenState extends State<LedgerListScreen> {

  final List<Map<String, String>> ledgerData = [
    {"month": "Mar", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Feb", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Jan", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Dec", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Nov", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Oct", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Sept", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "Aug", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "July", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "June", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "May", "due": "20,000", "payment": "20,000", "balance": "20,000"},
    {"month": "April", "due": "20,000", "payment": "20,000", "balance": "20,000"},
  ];
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
                color: Color.fromRGBO(31, 177, 152, 1),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Spacer(),
                    const Text(
                      "LEDGER",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Container(
              height: 21,
              width: 142,
              color: Colors.amber,
              child: const Text(
                "2021-2022",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontFamily: "Raleway",
                  color: Color.fromRGBO(239, 116, 60, 1),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              color: Color.fromRGBO(54, 159, 137, 1),
              //padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              padding: const EdgeInsets.only(left: 29,right: 29, top: 12, bottom: 14),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Month",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        fontSize: 12)),
                  //SizedBox(width:48,),
                  Text("Due",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        fontSize: 12)),
                  //SizedBox(width:48,),
                  Text("Payment",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        fontSize: 12)),
                  //SizedBox(width:48,),
                  Text("Balance",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        fontSize: 12)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: ledgerData.length,
                itemBuilder: (context, index) {
                  final data = ledgerData[index];
                  return Container(
                    padding: const EdgeInsets.only(left:30, right:34, bottom:16, top:16),
                    decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.3))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data["month"]!,
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          color: Color.fromRGBO(31, 177, 152, 1),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          )),
                        Text(data["due"]!,
                          style: TextStyle(
                          color: Color.fromRGBO(133, 133, 133, 1),
                          fontWeight: FontWeight.w500,
                          fontFamily: "Poppins",
                          fontSize: 12)),
                        Text(data["payment"]!,
                          style: TextStyle(
                          color: Color.fromRGBO(133, 133, 133, 1),
                          fontWeight: FontWeight.w500,
                          fontFamily: "Poppins",
                          fontSize: 12)),
                        Text(data["balance"]!,
                          style: TextStyle(
                          color: Color.fromRGBO(0, 0, 0, 1),
                          fontWeight: FontWeight.w500,
                          fontFamily: "Poppins",
                          fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
