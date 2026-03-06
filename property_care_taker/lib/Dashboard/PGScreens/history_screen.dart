import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/PGScreens/PGTenantDetailsScreen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PgHistoryTenantdetail_Screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PgTenantDetails.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  final String bedId;
  final Map<String, dynamic> bedData;
  final String pgId;
  final String roomId;
  final int roomNumber;

  final Map<String, dynamic> flatData;

  const HistoryScreen({
    super.key,
    required this.bedId,
    required this.bedData,
    required this.pgId,
    required this.roomId,
    required this.roomNumber,
    required this.flatData,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> beds = [];
  bool isLoading = true;
  List historyList = [];
  Map<String, String> profileImageMap = {};

  @override
  void initState() {
    super.initState();
    log("HistoryScreen initState called with bedId = ${widget.bedId}");
    fetchHistory();
  }

  Future<void> fetchProfileImages() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    for (var item in historyList) {
      final tenant = item["tenentId"];
      final tenantId = tenant?["_id"];

      if (tenantId == null) continue;
      if (profileImageMap.containsKey(tenantId)) continue;

      final url = Uri.parse(
        "${ApiConstants.fetchBrokerTenantProperty}?tenentId=$tenantId",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        final image = body["data"]["tenant"]?["profileImage"];

        if (image != null) {
          profileImageMap[tenantId] = image;
        }
      }
    }

    setState(() {});
  }

  Future<void> fetchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      log(
        "Fetching Bed History => ${ApiConstants.getBedHistory}/${widget.bedId}",
      );
      final url = Uri.parse("${ApiConstants.getBedHistory}/${widget.bedId}");

      log("Fetching Bed History => $url");

      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );
      log("PG Tenant API Status Code: ${response.statusCode}");
      log("PG Tenant API Response: ${response.body}");

      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body["success"] == true) {
        historyList = body["data"] ?? [];
        isLoading = false;

        setState(() {});

        // 🔥 Fetch profile images
        await fetchProfileImages();
      }

      if (response.statusCode == 200 && body["success"] == true) {
        setState(() {
          historyList = body["data"] ?? [];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("History error => $e");
      setState(() => isLoading = false);
    }
  }

  String formatDate(String? value) {
    if (value == null) return "";
    return value.contains("T") ? value.split("T").first : value;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (historyList.isEmpty) {
      return const Center(child: Text("No History Found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: historyList.length,
      itemBuilder: (context, index) {
        final item = historyList[index];
        final tenant = item["tenentId"];

        // ✅ DECLARE VARIABLES HERE
        final tenantId = tenant?["_id"];
        final imagePath = profileImageMap[tenantId];

        return InkWell(
          onTap: () {
            if (tenantId == null) return;

            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => PGHistoryTenantDetailScreen(
                      tenantId: tenantId,
                      pgId: widget.pgId,
                      roomId: widget.roomId,
                      roomNumber: widget.roomNumber,
                      bedData: widget.bedData,
                      flatData: widget.flatData,
                    ),
              ),
            );
          },
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage:
                      imagePath != null
                          ? NetworkImage(
                            "${ApiConstants.fileBaseUrl}$imagePath",
                          )
                          : null,
                  child:
                      imagePath == null
                          ? const Icon(Icons.person, color: Colors.grey)
                          : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    tenant?["name"] ?? "Unknown",
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  "Moved on ${formatDate(item["createdAt"])}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
