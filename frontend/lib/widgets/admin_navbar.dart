
import 'package:flutter/material.dart';

class AdminNavbar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AdminNavbar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const List<Map<String, dynamic>> navigationItems = [
    {
      'icon': Icons.home_outlined,
      'label': 'Home',
    },
    {
      'icon': Icons.menu_book_outlined,
      'label': 'Subject',
    },
    {
      'icon': Icons.people_outline,
      'label': 'Users',
    },
    {
      'icon': Icons.credit_card_outlined,
      'label': 'Payment',
    },
    {
      'icon': Icons.person_outline,
      'label': 'Profile',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 5, 20, 12),
        padding: const EdgeInsets.symmetric(
          vertical: 5,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
            navigationItems.length,
            (index) {
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () => onItemSelected(index),
                child: Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD1D9DD)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        navigationItems[index]['icon'] as IconData,
                        size: 23,
                        color: Colors.black87,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        navigationItems[index]['label'] as String,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
