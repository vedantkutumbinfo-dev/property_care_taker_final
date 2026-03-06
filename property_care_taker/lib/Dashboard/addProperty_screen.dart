import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/ApartmentScreens/appartmentInfo_screen.dart';
import 'package:property_care_taker/Dashboard/HouseScreens/houseInfo_screen.dart';
import 'package:property_care_taker/Dashboard/PGScreens/pgInfo_screen.dart';
import 'package:property_care_taker/Dashboard/home_Screen.dart';
import 'package:property_care_taker/Dashboard/propertiesList_screen.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  String? selectedOption;
  Map<String, bool> hoverStates = {
    'Apartment': false,
    'House': false,
    'PG': false,
  };

  Future<void> _navigateAndReturn(BuildContext context, Widget screen) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    if (result != null && result is Map<String, dynamic>) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
        (route) => false, // removes ALL previous routes
      );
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
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (_) => HomeScreen()),
                                (route) => false,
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
                          'ADD NEW PROPERTY',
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

            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Column(
                children: [
                  const SizedBox(height: 45),
                  _propertyOption(
                    context: context,
                    label: 'Apartment',
                    isSelected: selectedOption == 'Apartment',
                    isHovered: hoverStates['Apartment'] ?? false,
                    onTap:
                        () => _navigateAndReturn(
                          context,
                          const AppartmentInfoScreen(),
                        ),
                    onHoverChanged: (isHovering) {
                      setState(() {
                        hoverStates['Apartment'] = isHovering;
                        selectedOption = 'Apartment';
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _propertyOption(
                    context: context,
                    label: 'House',
                    isSelected: selectedOption == 'House',
                    isHovered: hoverStates['House'] ?? false,
                    onTap:
                        () => _navigateAndReturn(
                          context,
                          const HouseInfoScreen(),
                        ),
                    onHoverChanged: (isHovering) {
                      setState(() {
                        hoverStates['House'] = isHovering;
                        selectedOption = 'House';
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _propertyOption(
                    context: context,
                    label: 'PG',
                    isSelected: selectedOption == 'PG',
                    isHovered: hoverStates['PG'] ?? false,
                    onTap:
                        () => _navigateAndReturn(context, const PGInfoScreen()),
                    onHoverChanged: (isHovering) {
                      setState(() {
                        hoverStates['PG'] = isHovering;
                        selectedOption = 'PG';
                      });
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

  Widget _propertyOption({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
    required bool isSelected,
    required bool isHovered,
    required void Function(bool) onHoverChanged,
  }) {
    return MouseRegion(
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isSelected
                          ? const Color.fromRGBO(18, 94, 81, 1)
                          : Colors.white,
                  border: Border.all(
                    color:
                        isSelected || isHovered
                            ? const Color.fromRGBO(18, 94, 81, 1)
                            : const Color.fromRGBO(133, 133, 133, 1),
                    width: 5.0,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color:
                      isSelected || isHovered
                          ? const Color.fromRGBO(18, 94, 81, 1)
                          : const Color.fromRGBO(133, 133, 133, 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
