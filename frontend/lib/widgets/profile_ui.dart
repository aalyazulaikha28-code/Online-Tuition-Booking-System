
import 'dart:io';
import 'package:flutter/material.dart';
import 'custom_ui.dart';


class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final File? profileImage;
  final String? avatarUrl;
  final VoidCallback onImageTap;
  final String backgroundImage;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    required this.profileImage,
    required this.avatarUrl,
    required this.onImageTap,
    required this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (profileImage != null) {
      imageProvider = FileImage(profileImage!);
    } else if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      imageProvider = NetworkImage(avatarUrl!);
    }

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(40),
              ),
              child: Image.asset(
                backgroundImage,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: -40,
              child: GestureDetector(
                onTap: onImageTap,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 57,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 53,
                        backgroundColor: const Color(0xFFECCFD8),
                        backgroundImage: imageProvider,
                        child: imageProvider == null
                            ? const Icon(
                                Icons.admin_panel_settings,
                                size: 60,
                                color: AppColors.primaryPurple,
                              )
                            : null,
                      ),
                    ),
                    const Positioned(
                      bottom: 3,
                      right: 3,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.primaryPurple,
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 48),
        Text(
          name,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}


class ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 21),
            const SizedBox(width: 14),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class ProfileBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const ProfileBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, 'Home'),
      (Icons.search, 'Booking'),
      (Icons.menu_book_outlined, 'Class'),
      (Icons.credit_card, 'Payment'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          return GestureDetector(
            onTap: () => onTap(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: selectedIndex == index ? const Color(0xFFD9E0E5) : Colors.transparent,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[index].$1, size: 23),
                  const SizedBox(height: 2),
                  Text(items[index].$2, style: const TextStyle(fontSize: 9)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
