
import 'dart:io';
import 'package:flutter/material.dart';
import 'custom_ui.dart';

class UpdateProfileAvatar extends StatelessWidget {
  final File? image;
  final VoidCallback onTap;

  const UpdateProfileAvatar({
    super.key,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 75,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 69,
              backgroundColor: const Color(0xFFECCFD8),
              backgroundImage: image != null ? FileImage(image!) : null,
              child: image == null ? const Icon(Icons.person, size: 75, color: AppColors.primaryPurple) : null,
            ),
          ),
          const Positioned(
            bottom: 5,
            right: 5,
            child: Icon(Icons.edit, size: 25, color: Colors.black),
          ),
        ],
      ),
    );
  }
}

class UpdateProfileCard extends StatelessWidget {
  final Widget child;

  const UpdateProfileCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      color: AppColors.slateCard,
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }
}

class UpdateProfileActions extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onUpdate;

  const UpdateProfileActions({
    super.key,
    required this.onReset,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: SecondaryButton(text: 'RESET', onPressed: onReset),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 7,
          child: PrimaryPurpleButton(text: 'UPDATE', onPressed: onUpdate),
        ),
      ],
    );
  }
}
