import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PGTenantIssueTab extends StatefulWidget {
  final String tenantId;

  const PGTenantIssueTab({super.key, required this.tenantId});

  @override
  State<PGTenantIssueTab> createState() => _PGTenantIssueTabState();
}

class _PGTenantIssueTabState extends State<PGTenantIssueTab> {
  List issues = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchIssues();
  }

  // ---------------- FETCH ISSUES ----------------

  Future<void> fetchIssues() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final url = Uri.parse("${ApiConstants.baseUrl}/issue/fetchAllIssue");

      log("Fetching PG Issues => $url");

      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        final allIssues = body["data"];
        log("ALL ISSUES => ${jsonEncode(allIssues)}");

        setState(() {
          issues =
              allIssues.where((e) {
                final tenant = e["tenentId"];

                if (tenant == null) return false;

                // If populated object
                if (tenant is Map && tenant["_id"] != null) {
                  return tenant["_id"] == widget.tenantId;
                }

                // If direct string id
                return tenant.toString() == widget.tenantId;
              }).toList();

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      log("PG Issue Fetch Error => $e");
      setState(() => isLoading = false);
    }
  }

  // ---------------- UPDATE STATUS ----------------

  Future<void> updateIssueStatus(String issueId, String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";

      final url = Uri.parse("${ApiConstants.baseUrl}/issue/updateIssueStatus");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json", "x-access-token": token},
        body: jsonEncode({"issueId": issueId, "status": status}),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body["success"] == true) {
        fetchIssues();
      }
    } catch (e) {
      log("PG Update Status Error => $e");
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (issues.isEmpty) {
      return const Center(child: Text("No Issues Found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: issues.length,
      itemBuilder: (context, index) {
        final issue = issues[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ISSUE MESSAGE
              Text(
                issue["issueMessage"] ?? "",
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // SEGMENTED BUTTON
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // OPEN
                        GestureDetector(
                          onTap: () {
                            updateIssueStatus(issue["_id"], "Open");
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  issue["status"] == "Open"
                                      ? const Color(0xFF1FB198)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              "Open",
                              style: TextStyle(
                                color:
                                    issue["status"] == "Open"
                                        ? Colors.white
                                        : Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        // CLOSE
                        GestureDetector(
                          onTap: () {
                            updateIssueStatus(issue["_id"], "Close");
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  issue["status"] == "Close"
                                      ? const Color(0xFF1FB198)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              "Close",
                              style: TextStyle(
                                color:
                                    issue["status"] == "Close"
                                        ? Colors.white
                                        : Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // DATE
                  Text(
                    issue["createdAt"]?.toString().substring(0, 10) ?? "",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
