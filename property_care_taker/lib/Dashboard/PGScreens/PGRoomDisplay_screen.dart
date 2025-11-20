import 'package:flutter/material.dart';

class PGRoomDetailsScreen extends StatefulWidget {
  final String flatId;
  final int roomNumber;
  final int flatNumber;
  final String pgName;
  final List<dynamic> rooms;

  const PGRoomDetailsScreen({
    super.key,
    required this.flatId,
    required this.roomNumber,
    required this.flatNumber,
    required this.pgName,
    required this.rooms,
  });

  @override
  State<PGRoomDetailsScreen> createState() => _PGRoomDetailsScreenState();
}

class _PGRoomDetailsScreenState extends State<PGRoomDetailsScreen> {
  List<dynamic> beds = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    beds = widget.rooms;
    isLoading = false;
  }

  Future<void> fetchBeds() async {
    try {
      // Assuming you already have the full flat data in previous API response
      // Extract only the beds of required room here

      final roomData = ModalRoute.of(context)!.settings.arguments as Map;

      setState(() {
        beds = roomData["beds"]; // beds directly from backend
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error: $e");
    }
  }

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
                              Navigator.pop(context);
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Title (centered)
                        Text(
                          "PG | ${widget.flatNumber} | R${widget.roomNumber}",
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
            Text(
              "R${widget.roomNumber}",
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
  child: isLoading
      ? Center(child: CircularProgressIndicator())
      : beds.isEmpty
          ? const Center(child: Text("No beds found"))
          : ListView.builder(
              itemCount: beds.length,
              itemBuilder: (context, index) {
                final bed = beds[index];
                final status = bed["status"];
                final showColor = status == "Available"
                    ? Colors.green
                    : const Color.fromRGBO(141, 141, 141, 1);

                return ListTile(
                  leading: Container(
                    width: 5,
                    height: 40,
                    color: showColor,
                  ),
                  title: Text("Bed ${bed["bedNumber"]}"),
                  onTap: () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => PGBedDetailsScreen(
                    //       bedId: bed["_id"],
                    //       flatId: widget.flatId,
                    //       roomNumber: widget.roomNumber,
                    //     ),
                    //   ),
                    // );
                  },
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
