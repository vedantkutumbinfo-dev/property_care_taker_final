import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PGBedDetails_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/PGFlatDisplay.dart';
import 'package:property_care_taker/Dashboard/PGScreens/addTenent_screen.dart';

class PGRoomDetailsScreen extends StatelessWidget {
  const PGRoomDetailsScreen({super.key});

  final List<Map<String, dynamic>> beds = const [
    {"bed": "Bed 1", "names": ["Ashish"], "color": Color.fromRGBO(141, 141, 141, 1)},
    {"bed": "Bed 2", "names": [], "color": Colors.green},
    {"bed": "Bed 3", "names": ["Shyam", "Akash"], "color": Color.fromRGBO(239, 116, 60, 1)},
    {"bed": "Bed 4", "names": ["Arjun"], "color": Color.fromRGBO(141, 141, 141, 1)},
    {"bed": "Bed 5", "names": [], "color": Colors.green},
    {"bed": "Bed 6", "names": ["Ranjeet", "Akash"], "color": Color.fromRGBO(239, 116, 60, 1)},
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
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          PgScreen(),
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

                        // Title (centered)
                        const Text(
                          'PG | F101 | R1',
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
            const SizedBox(height: 23,),
            // Tab-like "Room 1"
            const Text(
                "Room 1",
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

            // Beds list
            Expanded(
              child: ListView.builder(
                itemCount: beds.length,
                itemBuilder: (context, index) {
                  final bed = beds[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                                context,
                        MaterialPageRoute(
                          builder: (context) => PGBedDetailsScreen(),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 4,
                            height: 40,
                            color: bed["color"],
                          ),
                          title: Text(
                            bed["bed"],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(bed["names"].length, (
                              nameIndex,
                            ) {
                              final name = bed["names"][nameIndex];
                              final Color bgColor =
                                  nameIndex == 0 &&
                                          bed["color"] ==
                                              const Color.fromRGBO(
                                                239,
                                                116,
                                                60,
                                                1,
                                              )
                                      ? const Color.fromRGBO(239, 116, 60, 1)
                                      : nameIndex == 0 &&
                                          bed["color"] ==
                                              const Color.fromRGBO(
                                                141,
                                                141,
                                                141,
                                                1,
                                              )
                                      ? const Color.fromRGBO(141, 141, 141, 1)
                                      : const Color.fromRGBO(22, 161, 99, 1);

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PGTenentDetailsScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        Divider(height: 1, color: Colors.grey[400]),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
            // Bottom skyline (as in screenshot)
            Center(
              child: Image.asset(
                'assets/images/addProperty.png',
                height: 262,
                width: 470,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
