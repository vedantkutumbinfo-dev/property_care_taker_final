import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:property_care_taker/Dashboard/HouseScreens/houseFlatTenentDetails_screen.dart';
import 'package:property_care_taker/Utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseFlatDisplayListScreen extends StatefulWidget {
  final String propertyId;
  final String houseName;

  const HouseFlatDisplayListScreen({
    super.key,
    required this.propertyId,
    required this.houseName,
  });

  @override
  State<HouseFlatDisplayListScreen> createState() =>
      _HouseFlatDisplayListScreenState();
}

class _HouseFlatDisplayListScreenState
    extends State<HouseFlatDisplayListScreen>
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
    log("Starting fetchFlats() for house ID: ${widget.propertyId}");

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    log("Token retrieved from SharedPreferences: $token");

    final url = Uri.parse("${ApiConstants.fetchHouseById}?id=${widget.propertyId}");
    log("Sending GET request to URL: $url");

    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'x-access-token': token,
      },
    );

    log("HTTP Response received. Status code: ${res.statusCode}");
    log("Raw response body: ${res.body}");

    if (res.statusCode != 200) {
      log("Request failed with status code: ${res.statusCode}");
      setState(() => isLoading = false);
      return;
    }

    final Map<String, dynamic> body = jsonDecode(res.body);
    log("Decoded JSON body: $body");

    if (body['success'] != true || body['data'] == null) {
      log("API returned success=false or data=null");
      setState(() => isLoading = false);
      return;
    }

    log("Parsing house data...");
    final houseData = body['data'];
    log("House data: $houseData");

    final List<dynamic> flats = houseData['flats'] as List<dynamic>? ?? [];
    log("Found ${flats.length} flat(s) in this house");

    final List<Map<String, dynamic>> flatList = [];

    for (final f in flats) {
      log("Parsing flat: $f");

      flatList.add({
        "flatNumber": f['flatNumber']?.toString() ?? '',
        "flatType": f['flatType']?.toString() ?? '',
        "status": f['status']?.toString() ?? '',
        "flatId": f['_id']?.toString() ?? '',

        // house-level fields
        "houseName": houseData['name'] ?? '',
        "houseAddress1": houseData['houseAddress1'] ?? '',
        "houseAddress2": houseData['houseAddress2'] ?? '',

        // owner info
        "ownerName": houseData['ownerName'] ?? '',
        "mobile": houseData['mobileNumber'] ?? '',
        "alternateMobile": houseData['altMoNo'] ?? '',
        "email": houseData['email'] ?? '',
        "ownerAddress": houseData['ownerAddress'] ?? '',

        // tenants (if any, else empty)
        "tenants": <String>[],
      });
    }

    log("Final parsed flat list: $flatList");

    setState(() {
      apartments = flatList;
      isLoading = false;
    });
  } catch (e, stackTrace) {
    log("Error fetching flats: $e");
    log("StackTrace: $stackTrace");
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
                              "${widget.houseName} (${apartments.length})",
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

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    height: 45,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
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

                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF1FB198),
                  unselectedLabelColor: Colors.grey,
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
                          : ListView.builder(
                            itemCount: apartments.length,
                            itemBuilder: (context, index) {
                              final flat = apartments[index];
                              final tenants = List<String>.from(
                                flat["tenants"] ?? [],
                              );

                              return Container(
                                color: Colors.white,
                                child: ListTile(
                                  onTap: () {
                                    log("Navigating with flatData: $flat");
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                HouseFlatTenentDetailsScreen(flatData: flat, propertyId: widget.propertyId,),
                                      ),
                                    );
                                  },
                                  title: Text(
                                    // show wing + flat number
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
                                                            Colors
                                                                .grey
                                                                .shade700,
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
                                ),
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
