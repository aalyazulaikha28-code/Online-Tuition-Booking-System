
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/admin_navbar.dart';

import 'admin_subject.dart';
import 'admin_users.dart';
import 'payment_records_screen.dart';
import 'admin_profile_screen.dart';

class AdminDashboard extends StatefulWidget {
  final int adminID;
  final String adminName;

  const AdminDashboard({
    super.key,
    required this.adminID,
    this.adminName = 'ADMIN NAME',
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  static const Color bgColor = Color(0xFFDDEDF8);
  static const Color blueColor = Color(0xFF4C6C83);

  late Future<Map<String, dynamic>> dashboardFuture;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    dashboardFuture = ApiService.getAdminDashboard();
  }

  void navigateTo(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void reloadDashboard() {
    setState(() {
      dashboardFuture = ApiService.getAdminDashboard();
    });
  }

  Widget customCard(
    Widget child, {
    Color color = Colors.white,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget statisticCard(
    String title,
    String number,
    String description,
    Color color,
  ) {
    return customCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            number,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(fontSize: 10),
          ),
        ],
      ),
      color: color,
    );
  }

  void showTutorDetails(dynamic tutor) {
    String tutorName = tutor is Map
        ? (tutor['tutorName'] ?? tutor['name'] ?? 'Tutor').toString()
        : tutor.toString();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(tutorName),
          content: const Text(
            'Tutor verification request is pending.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget tutorRequestsSection(List<dynamic> requests) {
    return customCard(
      Column(
        children: [
          const Text(
            'TUTOR VERIFICATION REQUEST',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),

          if (requests.isEmpty)
            const Text('No pending requests'),

          ...requests.map((tutor) {
            final tutorName = tutor is Map
                ? (tutor['tutorName'] ??
                    tutor['name'] ??
                    'Tutor').toString()
                : tutor.toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEAEAEA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tutorName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => showTutorDetails(tutor),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 11,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget dashboardContent(Map<String, dynamic> data) {
    final totalStudents =
        (data['totalStudents'] ?? 0).toString();

    final totalTutors =
        (data['totalTutors'] ?? 0).toString();

    final totalSubjects =
        (data['totalSubjects'] ?? 0).toString();

    final revenue =
        double.tryParse('${data['totalRevenue'] ?? 0}') ?? 0.0;

    final verificationRequests =
        (data['verificationRequests'] as List?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFFE7A79D),
              child: Icon(
                Icons.person,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hello 👋'),
                Text(
                  widget.adminName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),

        customCard(
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ADMIN CONTROL DESK',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Here's today's overview and report review of the system.",
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Image.asset(
                'assets/images/adminHome.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
            ],
          ),
          color: const Color(0xFF96ADBE),
        ),

        Row(
          children: [
            Expanded(
              child: statisticCard(
                'Student',
                totalStudents,
                'Registered student account',
                const Color(0xFFF8E5EF),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: statisticCard(
                'Tutor',
                totalTutors,
                'Registered tutor account',
                const Color(0xFFF8EFE8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: statisticCard(
                'Subject',
                totalSubjects,
                'Registered subject',
                const Color(0xFFF5E6F8),
              ),
            ),
          ],
        ),

        customCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Revenue',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF165A53),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Monitor system income generated from booking payment',
                style: TextStyle(fontSize: 11),
              ),
              const SizedBox(height: 15),
              Text(
                'RM ${revenue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          color: const Color(0xFFE6FAF2),
        ),

        tutorRequestsSection(verificationRequests),
      ],
    );
  }

  Widget buildDashboard() {
    return FutureBuilder<Map<String, dynamic>>(
      future: dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 50,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Failed to load dashboard data.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: reloadDashboard,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: Text('No dashboard data available.'),
          );
        }

        return dashboardContent(snapshot.data!);
      },
    );
  }

  Widget buildSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return buildDashboard();

      case 1:
        return AdminSubjectPage(
          adminID: widget.adminID,
          adminName: widget.adminName,
        );

      case 2:
        return AdminUsersPage(
          adminID: widget.adminID,
          adminName: widget.adminName,
        );

      case 3:
        return PaymentRecordsScreen(
          adminID: widget.adminID,
          adminName: widget.adminName,
        );

      case 4:
        return AdminProfileScreen(
          adminID: widget.adminID,
          admin: {
            'adminID': widget.adminID,
            'adminName': widget.adminName,
          },
        );

      default:
        return buildDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Container(
          color: bgColor,
          child: buildSelectedPage(),
        ),
      ),
      bottomNavigationBar: AdminNavbar(
        selectedIndex: selectedIndex,
        onItemSelected: navigateTo,
      ),
    );
  }
}
