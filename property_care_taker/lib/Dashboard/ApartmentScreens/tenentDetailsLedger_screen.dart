import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/apartmentFlatTenentDetails_screen.dart';

class ApartmentTenantDetailsScreen extends StatefulWidget {
  const ApartmentTenantDetailsScreen({super.key});

  @override
  State<ApartmentTenantDetailsScreen> createState() => _ApartmentTenantDetailsScreenState();
}

class _ApartmentTenantDetailsScreenState extends State<ApartmentTenantDetailsScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  // Track issue status per row (open/close)
  final Map<int, bool> _issueOpen = {};

  // Example status images
  final List<String> _statusImages = [
    "assets/images/unpaidIcon.png",
    "assets/images/partialIcon.png",
    "assets/images/paidIcon.png",
  ];

  // Track selected status per ledger row
  final Map<int, String> _selectedStatus = {};

   // Track expanded dropdown per row
  final Map<int, bool> _dropdownOpen = {};

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      color: const Color.fromRGBO(31, 177, 152, 1),
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 30),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color.fromRGBO(119, 119, 119, 1)),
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
              value,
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
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Initialize all rows with unpaid as default
    for (int i = 0; i < 6; i++) {
      _selectedStatus[i] = _statusImages[0]; // unpaid.png
      _dropdownOpen[i] = false;
      _issueOpen[i] = true; // true = openIcon, false = closeIcon
    }

    // Initialize all rows with unpaid as default
    for (int i = 0; i < 6; i++) {
      _selectedStatus[i] = _statusImages[0]; // unpaid.png
      _dropdownOpen[i] = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App bar section
            Container(
              color: const Color(0xFF00A187),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                              builder: (context) => ApartmentFlatTenentDetailsScreen(flatData: {}, propertyId: '',)),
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
                    'Rajat Shahu',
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

            // Tab bar
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF1FB198),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFF1FB198),
                tabs: const [
                  Tab(text: "Tenant Details"),
                  Tab(text: "Tenant Issue"),
                  Tab(text: "Ledger"),
                ],
              ),
            ),

            // Expanded TabBarView
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  //---------Tenant Details---------
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 12),
                          color: Colors.grey.shade200,
                          child: Row(
                            children: [
                              const Text(
                                "Tenant Details",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                ),
                              ),
                              const Spacer(),
                              Image.asset("assets/images/unallotedIcon.png"),
                            ],
                          ),
                        ),

                        _buildSectionTitle("Tenant Details"),
                        _buildDetailRow("Name", "Rajat Shahu"),
                        _buildDetailRow("Mobile Number", "+91 88888 88888"),
                        _buildDetailRow("Alternate Number", "+91 55555 55555"),
                        _buildDetailRow("Email Id", "admin@gmail.com"),
                        _buildDetailRow("Address", "Manewada , Nagpur"),

                        _buildSectionTitle("Flat Details"),
                        _buildDetailRow("Name", "Pawansut Apartment"),
                        _buildDetailRow("Wing", "A"),
                        _buildDetailRow("Type of Flat", "3 BHK"),
                        _buildDetailRow("Flat Number", "F 203"),
                        _buildDetailRow("Address", "Kamptee , Nagpur"),

                        _buildSectionTitle("Other Details"),
                        _buildDetailRow("Monthly Rent", "Rs. 25,000"),
                        _buildDetailRow("Joining Date", "25th Aug 2020"),
                        _buildDetailRow("Leaving Date", "-"),
                        _buildDetailRow("Rent Payment Date", "24th Sept 2020"),
                        _buildDetailRow("Security Deposit", "Rs. 50,000"),

                        _buildSectionTitle("Document Details"),
                        _buildDetailRow("Aadhar Number", "xxxx xxxx 2545"),
                      ],
                    ),
                  ),

                  // --------- Tab 2: Tenant Issues ---------
                  ListView.builder(
                    padding: const EdgeInsets.only(left: 20,right: 20),
                    itemCount: 6, // Replace with your actual issue count
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "I have paid for a rent this month, but did not update an account. What should I do?",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Image.asset("assets/images/openIcon.png"),
                                  
                                  SizedBox(width: 160,),
                                  Text("21st Oct 2021",
                                  style: TextStyle(
                                    fontFamily: 'Raleway',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // --------- Tab 3: Ledger ---------
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 15,),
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
                            "month": "March",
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
      ),
    );
  }
}
