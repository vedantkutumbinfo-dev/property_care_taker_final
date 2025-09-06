import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGDetails_screen.dart';
import 'package:property_care_taker/Dashboard/addProperty_screen.dart';
import 'package:property_care_taker/Dashboard/houseDetails_Screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
import 'package:provider/provider.dart';

class TenantsListScreen extends StatefulWidget {
  final Map<String, dynamic>? newProperty;
  const TenantsListScreen({super.key, this.newProperty});

  @override
  State<TenantsListScreen> createState() => TenantsListScreenState();
}

class TenantsListScreenState extends State<TenantsListScreen> {
  int _selectedTabIndex = 0;
  final List<String> tabs = ["All", "Apartment", "House", "PG"];


  @override
  void initState() {
    super.initState();
    if (widget.newProperty != null) {
      Future.microtask(() {
        context.read<PropertyProvider>().addProperty(
          widget.newProperty!.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        );
      });
    }
  }

  /// Filtered list based on selected tab
  List<Map<String, String>> get filteredProperties {
    final all = context.watch<PropertyProvider>().properties;
    if (_selectedTabIndex == 0) {
      return all
          .map((prop) => prop.map((k, v) => MapEntry(k, v.toString())))
          .toList();
    }
    String selectedType = tabs[_selectedTabIndex];
    return all
        .where((prop) =>
            prop['type']?.toLowerCase() == selectedType.toLowerCase())
        .map((prop) => prop.map((k, v) => MapEntry(k, v.toString())))
        .toList();
  }

  /// Count for each category
  Map<String, int> get categoryCounts {
    final all = context.watch<PropertyProvider>().properties;
    return {
      "All": all.length,
      "Apartment": all.where((e) => e['type']?.toLowerCase() == 'apartment').length,
      "House": all.where((e) => e['type']?.toLowerCase() == 'house').length,
      "PG": all.where((e) => e['type']?.toLowerCase() == 'pg').length,
    };
  }

  @override
  Widget build(BuildContext context) {
    final properties = filteredProperties;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color: const Color(0xFF00A187),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 156,
                      vertical: 12,
                    ),
                    child: const Text(
                      'TENANT LIST',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
                      final newProperty = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddPropertyScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D3E50),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text(
                      "+ Tenant",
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
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 12),
                itemCount: tabs.length,
                itemBuilder: (context, index) {
                  final selected = _selectedTabIndex == index;
                  final count = categoryCounts[tabs[index]] ?? 0;
        
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTabIndex = index),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "${tabs[index]} ($count)",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? const Color(0xFF27B89D)
                                  : Colors.grey,
                            ),
                          ),  
                          if (selected)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              height: 2,
                              width: 20,
                              color: const Color(0xFF27B89D),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.builder(
                itemCount: properties.length,
                padding: const EdgeInsets.only(bottom: 16),
                itemBuilder: (context, index) {
                  final item = properties[index];
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          final type = (item['type'] ?? '').toLowerCase();
                          if (type == 'apartment') {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (_) =>
                            //         ApartmentFlatDisplayListScreen(
                            //            propertyId: item['propertyId'] ?? '',
                            //            propertyName: item['name'] ?? '',
                            //         ),
                            //   ),
                            // );
                          } else if (type == 'pg') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PGDetailsScreen(PGData: item),
                              ),
                            );
                          } else if (type == 'house') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HouseDetailsScreen(HouseData: item),
                              ),
                            );
                          }
                        },
                        child: Container(
                          margin:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            // boxShadow: [
                            //   BoxShadow(
                            //     color: Colors.black.withOpacity(0.05),
                            //     blurRadius: 4,
                            //     offset: const Offset(0, 2),
                            //   ),
                            // ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item['name'] ?? 'No Name',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(80, 87, 122, 1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  "${item['units'] ?? 0} units",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(
                        thickness: 1,
                        color: Color.fromRGBO(133, 133, 133, 1),
                      ),
                    ],
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
