import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PGRoomDisplay_screen.dart';
import 'package:property_care_taker/Dashboard/dashboard.dart';
import 'package:property_care_taker/Dashboard/ledgerList_screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';
import 'package:property_care_taker/Dashboard/tenantsList_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Flat Tenant Details Demo",
      theme: ThemeData(primarySwatch: Colors.teal, fontFamily: "Poppins"),
      home: const PGBedDetailsScreen(),
    );
  }
}

class PGBedDetailsScreen extends StatefulWidget {
  const PGBedDetailsScreen({super.key});

  @override
  State<PGBedDetailsScreen> createState() => _PGBedDetailsScreenState();
}

class _PGBedDetailsScreenState extends State<PGBedDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 2;

  final List<Map<String, String>> tenants = [
    {"name": "Soham", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Shyam", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Er. Arjun", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Wasudev", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Dr. Roshan", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Kapil", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Deepak", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Fariya", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Chhakuli", "duration": "Aug. 2019 to Nov. 2020"},
    {"name": "Adv. Sonali", "duration": "Aug. 2019 to Nov. 2020"},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
    setState(() {}); // rebuild when tab changes
  });
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PropertyListScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TenantsListScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LedgerListScreen()),
        );
        break;
    }
  }

  // ---------- Bottom Navigation ----------
  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(4, (index) {
          final isSelected = _currentIndex == index;

          final List<String> icons = [
            'assets/images/homeIcon.png',
            'assets/images/propertiesIcon.png',
            'assets/images/tenentsIcon.png',
            'assets/images/ledgerIcon.png',
          ];

          final List<String> selectedIcons = [
            'assets/images/homeIconDark.png',
            'assets/images/propertiesIconDark.png',
            'assets/images/tenentsIconDark.png',
            'assets/images/ledgerIconDark.png',
          ];

          return GestureDetector(
            onTap: () => _onTabTapped(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isSelected ? selectedIcons[index] : icons[index],
                  width: 33,
                  height: 44,
                ),
                const SizedBox(height: 4),
                isSelected
                    ? const Icon(
                      Icons.arrow_drop_up,
                      color: Colors.black,
                      size: 20,
                    )
                    : const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(
            width: 10,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Text(
              value ?? '',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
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
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => PGRoomDetailsScreen(),
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Text(
                              'PG | F104 | R1 | B1',
                              style: TextStyle(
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
                const SizedBox(height: 23),
                // Tab-like "Room 1"
                const Text(
                  "B1 Details",
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const Divider(thickness: 1.5),
                    Container(
                      width: 215, // Width of the green patch
                      height: 2, // Height of the green patch
                      color: Color.fromRGBO(31, 177, 152, 1),
                    ),
                  ],
                ),
                //const SizedBox(height: 20),
                Container(
                  color: Colors.white,
                  child: TabBar(
                    labelStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    controller: _tabController,
                    labelColor: const Color(0xFF1FB198),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF1FB198),
                    tabs: const [
                      Tab(text: "Details"),
                      Tab(text: "Tenant History"),
                      Tab(text: "Ledger"),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 430,
                              color: Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "PG Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            buildDetailRow("Name", 'name'),
                            buildDetailRow("Wing", 'wing'),
                            buildDetailRow("Type of Flat", 'flatType'),
                            buildDetailRow("Flat Number", 'flatNumber'),
                            buildDetailRow("Room Number", 'roomNumber'),
                            buildDetailRow("Bed Number", 'bedNumber'),
                            buildDetailRow("Address", 'address'),
                            const SizedBox(height: 20),
                            Container(
                              width: 430,
                              color: Color.fromRGBO(31, 177, 152, 1),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 30),
                                child: Text(
                                  "Owner Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            buildDetailRow("Name", 'ownerName'),
                            buildDetailRow("Mobile Number", 'mobile'),
                            buildDetailRow(
                              "Alternate Number",
                              'alternateMobile',
                            ),
                            buildDetailRow("Email Id", 'email'),
                            buildDetailRow("Address", 'ownerAddress'),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                      //---------Tenant History Tab----------//
                      Stack(
                        children: [
                          ListView.builder(
                            padding: const EdgeInsets.only(),
                            itemCount: tenants.length,
                            itemBuilder: (context, index) {
                              final tenant = tenants[index];
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 30,right: 30),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 25,
                                          backgroundImage: AssetImage(
                                            "assets/images/profilePic.png",
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 12,
                                        ),
                                        
                                            Text(
                                              tenant['name'] ?? "",
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: "Poppins",
                                              ),
                                            ),
                                            Spacer(),
                                            Text(
                                              tenant['duration'] ?? "",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.w400,
                                                fontFamily: "Poppins",
                                              ),
                                            ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 13,),

                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Colors.grey,
                                  ),
                                ],
                              );
                            },
                          ),

                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Image.asset(
                              'assets/images/addProperty.png',
                              height: 262,
                              width: 470,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),

                      // --------- Tab 3: Ledger ---------//
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //SizedBox(height: 5,),
                        Center(
                          child: Text(
                            "2021-2022",
                            style: TextStyle(
                              fontFamily: 'Raleway',
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color.fromRGBO(239, 116, 60, 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                    
                        // Table header
                        Container(
                          color: Color.fromRGBO(54, 159, 137, 1),
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 8,
                          ),
                          child: Row(
                            children: const [
                              SizedBox(width: 20,),
                              Text(
                                "Month",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 55,),
                              Text(
                                "Due",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 80,), 
                              Text(
                                "Payment",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 45,),
                              Text(
                                "Balance",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  
                                ),
                              ),
                            ],
                          ),
                        ),
                    
                        // Ledger rows
                        ...[
                          {
                            "month": "Mar",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Feb",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Jan",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Dec",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Nov",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Oct",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Sept",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "Aug",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "July",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "June",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "May",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                          {
                            "month": "April",
                            "due": "20,000",
                            "payment": "20,000",
                            "balance": "20,000",
                          },
                        ].map((row) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 30,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  row["month"]!,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color.fromRGBO(31, 177, 152, 1),
                                  ),
                                ),
                                Text(row["due"]!,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color.fromRGBO(133, 133, 133, 1),
                                  ),
                                ),
                                
                                Text(row["payment"]!,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color.fromRGBO(133, 133, 133, 1),
                                  ),
                                ),
                                Text(
                                  row["balance"]!,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: Color.fromRGBO(0, 0, 0, 1),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar:_tabController.index == 0
      ? _buildBottomNavigationBar()
      : null,
    );
  }
}
