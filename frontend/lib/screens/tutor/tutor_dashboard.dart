import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../widgets/tutor_navbar.dart';
import '../../services/api_service.dart';
import 'manage_rating_screen.dart';
import 'manage_booking_screen.dart';
import 'manage_availability_screen.dart';
import 'manage_subjects_screen.dart';
import 'manage_profile.dart';

class TutorDashboard extends StatefulWidget {
  final int tutorID;
  final String tutorName;
  final VoidCallback onLogout;

  const TutorDashboard({
    super.key,
    required this.tutorID,
    required this.tutorName,
    required this.onLogout,
  });

  @override
  State<TutorDashboard> createState() => _TutorDashboardState();
}

class _TutorDashboardState extends State<TutorDashboard> {
  final Color backgroundColor = AppColors.background;
  final Color primaryColor = const Color(0xFF1269A6);
  final Color bannerColor = const Color(0xFF9CB4C6);

  int selectedIndex = 0;

  bool isLoading = false;
  List<dynamic> recentBookings = [];

  int totalBookings = 0;
  int totalTeachingSubjects = 0;
  double averageRating = 0.0;
  int totalRatings = 0;

  @override
  void initState() {
    super.initState();
    _fetchRecentBookings();
  }

  // NAVIGATION
  void navigateTo(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  // FETCH TUTOR BOOKINGS
  Future<void> _fetchRecentBookings() async {
    setState(() {
      isLoading = true;
    });

    try {
      final bookings =
          await ApiService.getTutorBookings(widget.tutorID);

      final subjects =
          await ApiService.getTutorSubjects(widget.tutorID);

      final rating =
          await ApiService.getTutorRating(widget.tutorID);

      if (!mounted) return;

      setState(() {
        totalBookings = bookings.length;
        totalTeachingSubjects = subjects.length;
        recentBookings = bookings.take(1).toList();

        averageRating =
            double.tryParse(
              rating['averageRating'].toString(),
            ) ??
            0.0;

        totalRatings =
            int.tryParse(
              rating['totalRatings'].toString(),
            ) ??
            0;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Dashboard error: $e');
    }
  }

  // OPEN RATINGS
  void _openRatings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ManageRatingsScreen(
          tutorID: widget.tutorID,
        ),
      ),
    );
  }

  // FORMAT DATE
  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // FORMAT TIME
  String formatTime(dynamic value) {
    if (value == null) return '--';

    final parts = value.toString().split(':');

    if (parts.length < 2) return value.toString();

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:$minute $period';
  }

  // STATUS COLOR
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'approved':
      case 'completed':
        return Colors.green;

      case 'pending':
        return Colors.orange;

      case 'rejected':
      case 'cancelled':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // TUTOR HEADER
  Widget buildTutorHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFB5D9C4),
            child: Icon(
              Icons.person,
              size: 27,
              color: Color(0xFF426D54),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello 👋🏻',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  '${widget.tutorName} !',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: _openRatings,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE0D8D0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    averageRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 3),

                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 13,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 5),

          IconButton(
            onPressed: _fetchRecentBookings,
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  // TEACHING PORTAL BANNER
  Widget buildTutorBanner() {
    return Container(
      height: 115,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'TEACHING PORTAL DESK',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  "Here's today's overview and records of the booking and classes.",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          const Icon(
            Icons.school,
            size: 55,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  // STATISTICS SECTION
  Widget buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Teaching Subjects',
            value: totalTeachingSubjects.toString(),
            description: 'Your total teaching subjects',
            color: const Color(0xFFFFF0E9),
            valueColor: Colors.black,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            title: 'Total Booking',
            value: totalBookings.toString(),
            description: 'Your total booking records',
            color: const Color(0xFFF8E9FA),
            valueColor: Colors.black,
          ),
        ),
      ],
    );
  }

  // INDIVIDUAL STATISTIC CARD
  Widget _buildStatCard({
    required String title,
    required String value,
    required String description,
    required Color color,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  // MANAGE AVAILABILITY BUTTON
  Widget buildManageAvailabilityButton() {
    return SizedBox(
      width: double.infinity,
      height: 43,
      child: ElevatedButton(
        onPressed: () {
          navigateTo(2);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'MANAGE AVAILABILITY',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // RECENT BOOKING TITLE
  Widget buildRecentBookingTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Recent Booking Request',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          GestureDetector(
            onTap: () {
              navigateTo(1);
            },
            child: Text(
              'View All',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RECENT BOOKING CARD
  Widget buildRecentBookings() {
    if (isLoading) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 225),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: recentBookings.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 35,
                      color: Colors.grey,
                    ),

                    SizedBox(height: 8),

                    Text(
                      'No booking requests yet.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: recentBookings.map((booking) {
                final status =
                    booking['status']?.toString() ?? 'Unknown';

                final statusColor = getStatusColor(status);

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              booking['studentName']?.toString() ??
                                  'Unknown Student',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${booking['subjectName'] ?? 'Subject'} - '
                        '${formatDate(booking['bookingDate'])}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        '${formatTime(booking['startTime'])} - '
                        '${formatTime(booking['endTime'])}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  // MAIN UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: selectedIndex == 4
            ? TutorProfileScreen(
                tutorID: widget.tutorID,
                tutor: {},
                onLogout: widget.onLogout,
              )
            : selectedIndex == 1
                ? ManageBookingsScreen(
                    tutorID: widget.tutorID,
                  )
                : selectedIndex == 2
                    ? ManageAvailabilityScreen(
                        tutorID: widget.tutorID,
                      )
                    : selectedIndex == 3
                        ? ManageSubjectsScreen(
                            tutorID: widget.tutorID,
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchRecentBookings,
                            child: SingleChildScrollView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 12),

                                  buildTutorHeader(),

                                  const SizedBox(height: 18),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: buildTutorBanner(),
                                  ),

                                  const SizedBox(height: 12),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: buildStatistics(),
                                  ),

                                  const SizedBox(height: 12),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child:
                                        buildManageAvailabilityButton(),
                                  ),

                                  const SizedBox(height: 15),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: buildRecentBookingTitle(),
                                  ),

                                  const SizedBox(height: 8),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: buildRecentBookings(),
                                  ),

                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
      ),

      bottomNavigationBar: TutorNavbar(
        selectedIndex: selectedIndex,
        onItemSelected: navigateTo,
      ),
    );
  }
}
