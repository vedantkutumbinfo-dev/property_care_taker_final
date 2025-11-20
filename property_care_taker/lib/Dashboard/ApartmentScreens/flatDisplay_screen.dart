import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/ApartmentScreens/addFlat_screen.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/apartmentFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApartmentFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String propertyName;

  const ApartmentFlatDisplayListScreen({
    super.key,
    required this.propertyId,
    required this.propertyName,
  });

  @override
  State<ApartmentFlatDisplayListScreen> createState() =>
      _ApartmentFlatDisplayListScreenState();
}

class _ApartmentFlatDisplayListScreenState
    extends State<ApartmentFlatDisplayListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<String> get tabs {
    final all = apartments.length;
    final booked = apartments.where((f) => f["tenants"].isNotEmpty).length;
    final available = apartments.where((f) => f["tenants"].isEmpty).length;
    final notice = 0; // update once you track notice flats

    return [
      "All ($all)",
      "Booked ($booked)",
      "Available ($available)",
      "Notice ($notice)",
    ];
  }

  List<Map<String, dynamic>> apartments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    fetchFlats();
  }

  Future<void> fetchFlats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      log("Token used for request: $token");
      log("Fetching flats for property ID: ${widget.propertyId}");

      final url = Uri.parse(
        "${ApiConstants.fetchPropertyById}?id=${widget.propertyId}",
      );

      final res = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
        },
      );

      log("Status code: ${res.statusCode}");
      log("Raw response body: ${res.body}");

      if (res.statusCode != 200) {
        log("Request failed with status: ${res.statusCode}");
        setState(() => isLoading = false);
        return;
      }

      final Map<String, dynamic> body = jsonDecode(res.body);
      // log("Decoded response body: $body");

      if (body['success'] != true || body['data'] == null) {
        log("API returned success=false or missing data");
        setState(() => isLoading = false);
        return;
      }

      final List<dynamic> wings =
          body['data']['details'] as List<dynamic>? ?? [];
      //log("Wings list: $wings");

      final List<Map<String, dynamic>> flatList = [];
      for (final wing in wings) {
        final String wingName = wing['wing']?.toString() ?? '';
        final List<dynamic> flats = wing['flats'] as List<dynamic>? ?? [];

        for (final f in flats) {
          flatList.add({
            "wing": wingName,
            "flatNumber": f['flatNumber']?.toString() ?? '',
            "flatType": f['flatType']?.toString() ?? '',
            "status": f['status']?.toString() ?? '',
            "flatId": f['_id']?.toString() ?? '',
            "name": body['data']['name'] ?? '',
            "address":
                "${body['data']['propertyAddress1'] ?? ''}, ${body['data']['propertyAddress2'] ?? ''}",

            // property-level fields (attach separately if you want)
            "propertyName": body['data']['name'] ?? '',
            "propertyAddress1": body['data']['propertyAddress1'] ?? '',
            "propertyAddress2": body['data']['propertyAddress2'] ?? '',

            // owner details
            "ownerName": f['ownerName']?.toString() ?? '',
            "mobile": f['mobileNumber']?.toString() ?? '',
            "alternateMobile": f['altMoNo']?.toString() ?? '',
            "email": f['email']?.toString() ?? '',
            "ownerAddress": f['ownerAddress']?.toString() ?? '',

            // tenants list
            "tenants":
                f['tenants'] != null
                    ? List<String>.from(f['tenants'] as List)
                    : <String>[],
          });
        }
      }

      setState(() {
        apartments = flatList;
        isLoading = false;
      });

      log("Final parsed flat list: $flatList");
    } catch (e) {
      log("Error fetching flats: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 430,
                //fit: BoxFit.cover,
              ),
            ),

            Column(
              children: [
                Builder(
                  builder:
                      (context) => Container(
                        color: const Color(0xFF00A187),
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
                                onTap: () => Navigator.pop(context),
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              "${widget.propertyName} (${apartments.length})",
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                ),

                Container(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, color: Colors.grey),
                              SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: "Search",
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => AppartmentAddFlatScreen(
                                    propertyId: widget.propertyId,
                                    propertyName: widget.propertyName,
                                  ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D3E50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          "+ Flat",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1FB198),
                  unselectedLabelColor: Color.fromRGBO(133, 133, 133, 1),
                  indicatorColor: const Color(0xFF1FB198),
                  tabs: tabs.map((t) => Tab(text: t)).toList(),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child:
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : apartments.isEmpty
                          ? const Center(child: Text("No flats found"))
                          : ListView.separated(
                            itemCount: apartments.length,
                            separatorBuilder:
                                (context, index) => const Divider(
                                  color: Colors.grey, // divider color
                                  thickness: 1, // divider thickness
                                  height: 1, // space taken by divider
                                ),
                            itemBuilder: (context, index) {
                              final flat = apartments[index];
                              final tenants = List<String>.from(
                                flat["tenants"] ?? [],
                              );

                              return ListTile(
                                onTap: () {
                                  log("Navigating with flatData: $flat");
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              ApartmentFlatTenentDetailsScreen(
                                                flatData: flat,
                                                propertyId: widget.propertyId,
                                              ),
                                    ),
                                  );
                                },
                                title: Text(
                                  "${flat["wing"]} ${flat["flatNumber"]}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                                ),
                                trailing:
                                    tenants.isNotEmpty
                                        ? Wrap(
                                          spacing: 6,
                                          children:
                                              tenants.map((t) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    log("Tapped on $t");
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade700,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      t,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                        )
                                        : null,
                              );
                            },
                          ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
