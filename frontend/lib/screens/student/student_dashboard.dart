import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';
import '../../widgets/student_navbar.dart';
import 'student_profile.dart';
import 'student_booking.dart';
import 'student_status.dart';
import 'student_payment.dart';
import '../login_screen.dart';

class StudentDashboard extends StatefulWidget {
  final int studentID;

  const StudentDashboard({
    super.key,
    required this.studentID,
  });

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final Color backgroundColor = AppColors.background;
  final Color primaryColor = const Color(0xFF1B625F);
  final Color bannerColor = const Color(0xFF9CB4C6);
  final Color chartActiveBlue = const Color(0xFF1849D6);
  final Color chartInactiveGrey = const Color(0xFFC2C9D1);

  int selectedIndex = 0;
  bool isLoading = true;
  String? errorMessage;

  Map<String, dynamic>? student;
  Map<String, dynamic>? latestPayment;
  List<Map<String, dynamic>> upcomingSessions = [];
  List<Map<String, dynamic>> paymentHistory = [];
  double? totalPaymentFromApi;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // LOAD DASHBOARD DATA
  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getStudentDashboard(
        studentID: widget.studentID,
      );

      if (!mounted) return;

      setState(() {
        student = result['student'] == null
            ? null
            : Map<String, dynamic>.from(result['student']);

        latestPayment = result['latestPayment'] == null
            ? null
            : Map<String, dynamic>.from(result['latestPayment']);

        upcomingSessions = (result['upcomingSessions'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        paymentHistory = (result['paymentHistory'] as List? ??
                result['payments'] as List? ??
                [])
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        totalPaymentFromApi =
            double.tryParse(result['totalPayment']?.toString() ?? '');

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // STUDENT INFORMATION
  String get studentName => student?['studentName']?.toString() ?? 'Student';

  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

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

  String formatAmount(double amount) {
    return 'RM ${amount.toStringAsFixed(2)}';
  }

  // ANALYTICS HELPERS (AUG - DEC FROM DATABASE)
  List<MonthAnalytics> buildMonthlyAnalytics() {
    const List<Map<String, dynamic>> monthConfigs = [
      {'month': 8, 'label': 'Ogos'},
      {'month': 9, 'label': 'Sep'},
      {'month': 10, 'label': 'Oct'},
      {'month': 11, 'label': 'Nov'},
      {'month': 12, 'label': 'Dec'},
    ];

    final Map<int, double> totalsByMonth = {
      8: 0,
      9: 0,
      10: 0,
      11: 0,
      12: 0,
    };

    for (final item in paymentHistory) {
      final status = (item['paymentStatus'] ?? item['status'] ?? '')
          .toString()
          .toLowerCase();
      if (status == 'rejected' || status == 'cancelled' || status == 'failed') {
        continue;
      }

      final amount = double.tryParse(
            (item['amount'] ?? item['totalAmount'] ?? 0).toString(),
          ) ??
          0;

      final rawDate = item['paymentDate'] ?? item['createdAt'] ?? item['date'];
      final parsedDate = DateTime.tryParse(rawDate?.toString() ?? '');
      if (parsedDate != null && totalsByMonth.containsKey(parsedDate.month)) {
        totalsByMonth[parsedDate.month] =
            (totalsByMonth[parsedDate.month] ?? 0) + amount;
      }
    }

    final currentMonth = DateTime.now().month;
    final highlightedMonth =
        totalsByMonth.containsKey(currentMonth) ? currentMonth : 12;

    return monthConfigs.map((entry) {
      final int monthNum = entry['month'] as int;
      final String label = entry['label'] as String;
      return MonthAnalytics(
        month: monthNum,
        label: label,
        amount: totalsByMonth[monthNum] ?? 0,
        isHighlighted: monthNum == highlightedMonth,
      );
    }).toList();
  }

  double calculateTotalPayment(List<MonthAnalytics> monthlyData) {
    if (totalPaymentFromApi != null) {
      return totalPaymentFromApi!;
    }
    return monthlyData.fold<double>(0, (sum, item) => sum + item.amount);
  }

  // NAVIGATION
  void navigateTo(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void findTutor() {
    setState(() {
      selectedIndex = 1;
    });
  }

  void seeAllBookings() {
    setState(() {
      selectedIndex = 2;
    });
  }

  // STATUS COLOR
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'paid':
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

  // STUDENT HEADER
  Widget buildStudentHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 27,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 35, color: Colors.brown),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello 👋🏻',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 3),
                Text(
                  '$studentName !',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: loadDashboard,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh dashboard',
          ),
        ],
      ),
    );
  }

  // FIND TUTOR BANNER
  Widget buildTutorBanner() {
    return CustomCard(
      color: bannerColor,
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "LET'S MAKE LEARNING EASIER!",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Find your preferred tutor & master your subjects today.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 13),
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: findTutor,
                    style: AppStyles.button(primaryColor).copyWith(
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 14),
                      ),
                    ),
                    child: const Text(
                      'Find Your Tutor',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.school, size: 78, color: Colors.white),
        ],
      ),
    );
  }

  // TOTAL PAYMENT ANALYTICS
  Widget buildPaymentAnalytics() {
    final monthlyData = buildMonthlyAnalytics();
    final totalAmount = calculateTotalPayment(monthlyData);
    final maxAmount = monthlyData.fold<double>(
      0,
      (maxVal, item) => item.amount > maxVal ? item.amount : maxVal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Payment Analytics',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          CustomCard(
            color: Colors.white,
            radius: 20,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Payment',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: chartActiveBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatAmount(totalAmount),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 135,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: monthlyData.map((item) {
                      final double barHeight =
                          (maxAmount > 0 && item.amount > 0)
                              ? (92.0 * (item.amount / maxAmount))
                                  .clamp(8.0, 92.0)
                              : 0.0;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => navigateTo(3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 34,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: item.isHighlighted
                                      ? chartActiveBlue
                                      : chartInactiveGrey,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.isHighlighted
                                      ? chartActiveBlue
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: item.isHighlighted
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: item.isHighlighted
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // UPCOMING SESSION TITLE
  Widget buildUpcomingSessionTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Upcoming Session',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E5B73),
            ),
          ),
          GestureDetector(
            onTap: seeAllBookings,
            child: Text(
              'See All',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SESSION CARD
  Widget buildSessionCard(Map<String, dynamic> session) {
    final tutor = session['tutorName']?.toString() ?? 'Unknown tutor';
    final subject = session['subjectName']?.toString() ?? 'Unknown subject';
    final date = formatDate(session['bookingDate']);
    final time =
        '${formatTime(session['startTime'])} - ${formatTime(session['endTime'])}';
    final status = session['bookingStatus']?.toString() ?? 'Unknown';
    final statusColor = getStatusColor(status);

    final words = tutor
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
    final initials = words.isEmpty ? '?' : words;

    return CustomCard(
      color: Colors.white,
      radius: 17,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: const Color(0xFF8AA4E8),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF3E63C9),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tutor,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 23, color: Color(0xFF8AA4E8)),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                time,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // UPCOMING SESSIONS
  Widget buildUpcomingSessions() {
    if (upcomingSessions.isEmpty) {
      return CustomCard(
        color: Colors.white,
        radius: 17,
        padding: const EdgeInsets.all(25),
        child: const Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 40,
              color: Colors.grey,
            ),
            SizedBox(height: 10),
            Text(
              'No upcoming sessions yet.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            SizedBox(height: 5),
            Text(
              'Book a tutor to start your learning journey!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.black45),
            ),
          ],
        ),
      );
    }

    return Column(
      children: upcomingSessions.map((session) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: buildSessionCard(session),
        );
      }).toList(),
    );
  }

  // LOADING
  Widget buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  // ERROR
  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 45),
            const SizedBox(height: 12),
            const Text(
              'Unable to load dashboard.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: loadDashboard,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // DASHBOARD CONTENT
  Widget buildDashboardContent() {
    return RefreshIndicator(
      onRefresh: loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            buildStudentHeader(),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildTutorBanner(),
            ),
            const SizedBox(height: 22),
            buildPaymentAnalytics(),
            const SizedBox(height: 22),
            buildUpcomingSessionTitle(),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildUpcomingSessions(),
            ),
            const SizedBox(height: 25),
          ],
        ),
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
          ? StudentProfileScreen(
              studentID: widget.studentID,
              student: student ?? {},
              onLogout: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
            )
            : selectedIndex == 1
                ? StudentBookingScreen(
                    studentID: widget.studentID,
                  )
                : selectedIndex == 2
                    ? StudentStatusScreen(
                        studentID: widget.studentID,
                      )
                    : selectedIndex == 3
                        ? StudentPaymentScreen(
                            studentID: widget.studentID,
                          )
                        : isLoading
                            ? buildLoading()
                            : errorMessage != null
                                ? buildError()
                                : buildDashboardContent(),
      ),
      bottomNavigationBar: StudentNavbar(
        selectedIndex: selectedIndex,
        onItemSelected: navigateTo,
      ),
    );
  }
}

class MonthAnalytics {
  final int month;
  final String label;
  final double amount;
  final bool isHighlighted;

  const MonthAnalytics({
    required this.month,
    required this.label,
    required this.amount,
    required this.isHighlighted,
  });
}