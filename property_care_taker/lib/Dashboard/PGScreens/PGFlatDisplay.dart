import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PGRoomDisplay_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PG Rooms',
      theme: ThemeData(primarySwatch: Colors.teal, fontFamily: 'Poppins'),
      home: const PgScreen(),
    );
  }
}

class PgScreen extends StatelessWidget {
  const PgScreen({super.key});

  final List<Map<String, dynamic>> flats = const [
    {
      "flat": "F 101",
      "rooms": [true, true, true, true, true],
    },
    {
      "flat": "F 103",
      "rooms": [false, true, true, true, true],
    },
    {
      "flat": "F 104",
      "rooms": [true, false, true, false, false],
    },
    {
      "flat": "F 105",
      "rooms": [false, true, true, true, true],
    },
    {
      "flat": "F 201",
      "rooms": [false, true, false, false, false],
    },
    {
      "flat": "F 202",
      "rooms": [false, true, false, true, true],
    },
    {
      "flat": "F 204",
      "rooms": [false, true, false, false, false],
    },
    {
      "flat": "F 303",
      "rooms": [false, true, false, false, false],
    },
    {
      "flat": "F 305",
      "rooms": [false, true, true, true, true],
    },
    {
      "flat": "F 402",
      "rooms": [true, false, false, false, false],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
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
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder:
                              //         (context) =>
                              //             FlatTenentDetailsScreen(),
                              //   ),
                              // );
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Title (centered)
                        const Text(
                          'PG',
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
            const SizedBox(height: 8),
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 36,
                width: 370,
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: "Search",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
              ),
            ),
            // List of Flats
            Expanded(
              child: Stack(
                children: [
                  // Bottom Image
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Image.asset(
                      "assets/images/addProperty.png",
                      fit: BoxFit.cover,
                      height: 262,
                      width: 470,
                    ),
                  ),

                  // Scrollable ListView over image
                  ListView.builder(
                    itemCount: flats.length,
                    itemBuilder: (context, index) {
                      final flat = flats[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 10,
                        ),
                        child: Column(
                          children: [
                            Row(
                              //crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 41,
                                  width: 6,
                                  color: Color.fromRGBO(80, 87, 122, 1),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  flat["flat"],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 29),
                                Row(
                                  children: List.generate(5, (roomIndex) {
                                    bool isActive = flat["rooms"][roomIndex];
                                    return Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4.0,
                                          ),
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  isActive ? Color.fromRGBO(22,161,99,1,): Color.fromRGBO(141, 141, 141, 1),
                                              minimumSize: const Size(31, 34),
                                              //maximumSize: const Size(60, 45),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 8,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                //borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (context) =>
                                                          PGRoomDetailsScreen(),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              "R${roomIndex + 1}",
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                    );
                                  }),
                                ),
                              ],
                            ),
                            Divider(thickness: 1, color: Color.fromRGBO(141, 141, 141, 1)),
                          ],
                        ),
                      );
                    },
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
