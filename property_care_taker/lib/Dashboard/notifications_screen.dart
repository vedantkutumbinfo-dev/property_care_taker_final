import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/home_Screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Sample data with toggle state
  final List<Map<String, dynamic>> notifications = List.generate(
    6,
    (index) => {
      'name': 'Rajat Shahu',
      'message':
          'I have paid for a rent this month, but did not update an account. What should I do?',
      'date': '21st Oct 2021',
      'isOpen': true, // default status
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color: const Color.fromRGBO(31, 177, 152, 1),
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
                                          HomeScreen(),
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
                          'Notification',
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
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 30, right: 30, top: 20),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return NotificationCard(
                    name: item['name'],
                    message: item['message'],
                    date: item['date'],
                    isOpen: item['isOpen'],
                    onToggle: (bool newStatus) {
                      setState(() {
                        notifications[index]['isOpen'] = newStatus;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationCard extends StatefulWidget {
  final String name;
  final String message;
  final String date;
  final bool isOpen;
  final ValueChanged<bool> onToggle;

  const NotificationCard({
    super.key,
    required this.name,
    required this.message,
    required this.date,
    required this.isOpen,
    required this.onToggle,
  });

  @override
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  late bool isOpen;

  @override
  void initState() {
    super.initState();
    isOpen = widget.isOpen;
  }

  void _toggle() {
    setState(() {
      isOpen = !isOpen; // toggle state
      widget.onToggle(isOpen); // notify parent
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 138,
      width: 370,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            blurRadius: 4,
            color: Colors.black45,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color.fromRGBO(18, 94, 81, 1),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            widget.message,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Colors.black87),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Toggle icon (Open / Close)
              GestureDetector(
                onTap: _toggle,
                child: Image.asset(
                  isOpen
                      ? 'assets/images/openIcon.png'
                      : 'assets/images/closeIcon.png',
                  width: 101,
                  height: 24,
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  widget.date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
