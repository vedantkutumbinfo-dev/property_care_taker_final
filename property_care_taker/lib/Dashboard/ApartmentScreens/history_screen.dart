import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/Apartmenthistory_tenant_details_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/tenant_details_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  final String flatId;
  final Map<String, dynamic> flatData;

  const HistoryScreen({
    super.key,
    required this.flatId,
    required this.flatData,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool isLoading = true;
  List historyList = [];
  Map<String, String> profileImageMap = {};

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final url = Uri.parse("${ApiConstants.getFlatHistory}/${widget.flatId}");

      log("Fetching History => $url");

      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );
      log("History Response => ${response.body}");

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        historyList = body["data"] ?? [];
        isLoading = false;

        setState(() {});

        await fetchProfileImages(); // 🔥 ADD THIS
      }

      if (response.statusCode == 200 && body["success"] == true) {
        setState(() {
          historyList = body["data"];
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

        if (image != null && image.isNotEmpty) {
          profileImageMap[tenantId] = image;
        }
      }
    }

    setState(() {});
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

        final tenantId = tenant?["_id"];
        final imagePath = profileImageMap[tenantId];

        // ✅ CORRECT IMAGE URL
        final imageUrl =
            imagePath != null
                ? "${ApiConstants.fileBaseUrl}/${imagePath.replaceFirst("public/", "")}"
                : null;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (tenantId == null) return;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => HistoryTenantDetailsScreen(
                        tenantId: tenantId,
                        flatData: widget.flatData,
                      ),
                ),
              );
            },
            child: Container(
              width: double.infinity,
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
                        imageUrl != null ? NetworkImage(imageUrl) : null,
                    child:
                        imageUrl == null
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
          ),
        );
      },
    );
  }
}
