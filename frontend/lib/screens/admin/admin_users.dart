
import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import 'manage_students.dart';
import 'manage_tutors.dart';

class AdminUsersPage extends StatelessWidget {
  final int adminID;
  final String adminName;

  const AdminUsersPage({
    super.key,
    required this.adminID,
    required this.adminName,
  });

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              const Text(
                'Manage Users',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Manage student and tutor accounts.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 28),

              // MANAGE STUDENTS
              _userOption(
                context,
                title: 'Manage Students',
                subtitle: 'View and manage student accounts',
                icon: Icons.school_outlined,
                onTap: () => _openPage(
                  context,
                  const ManageStudentsScreen(),
                ),
              ),

              const SizedBox(height: 16),

              // MANAGE TUTORS
              _userOption(
                context,
                title: 'Manage Tutors',
                subtitle: 'View and manage tutor accounts',
                icon: Icons.person_outline,
                onTap: () => _openPage(
                  context,
                  const ManageTutorsScreen(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // USER OPTION CARD
  Widget _userOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: CustomCard(
        color: Colors.white,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 28,
                color: AppColors.primaryPurple,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
