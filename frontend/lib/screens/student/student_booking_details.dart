
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_ui.dart';
import '../../widgets/custom_ui.dart';

class StudentBookingDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  const StudentBookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  State<StudentBookingDetailsScreen> createState() =>
      _StudentBookingDetailsScreenState();
}

class _StudentBookingDetailsScreenState
    extends State<StudentBookingDetailsScreen> {
  bool isCancelling = false;

  String displayStatus(dynamic status) {
    if (status == 'Confirmed') return 'Approved';
    return status?.toString() ?? 'Pending';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFF5CCB62);
      case 'Rejected':
        return const Color(0xFFD05A5A);
      default:
        return const Color(0xFFD2A344);
    }
  }

  String formatDate(dynamic date) {
    if (date == null) return '-';

    final parsedDate = DateTime.parse(date.toString());

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${weekdays[parsedDate.weekday - 1]}, '
        '${parsedDate.day} ${months[parsedDate.month - 1]}';
  }

  String formatTime(dynamic time) {
    if (time == null) return '-';

    final parts = time.toString().split(':');
    int hour = int.parse(parts[0]);
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';

    hour = hour % 12;
    if (hour == 0) hour = 12;

    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> cancelBooking() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text(
          'Are you sure you want to cancel this booking?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      isCancelling = true;
    });

    try {
      await ApiService.cancelStudentBooking(
        studentID: int.parse(
          widget.booking['studentID'].toString(),
        ),
        tutorID: int.parse(
          widget.booking['tutorID'].toString(),
        ),
        bookingDate: widget.booking['bookingDate']
            .toString()
            .split('T')
            .first,
        subjectCode: int.parse(
          widget.booking['subjectCode'].toString(),
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking cancelled successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isCancelling = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel booking: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    final status = displayStatus(
      booking['bookingStatus'],
    );

    final statusColor = getStatusColor(status);

    final rate = booking['teachingRate'];

    final canCancel =
        status == 'Pending' || status == 'Approved';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFB8C8D1),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.black54,
                        size: 17,
                      ),
                    ),
                  ),

                  const Expanded(
                    child: Text(
                      'Booking Details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  const SizedBox(width: 34),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                child: Column(
                  children: [
                    // SUBJECT CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(
                        18, 14, 18, 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 7,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'SUBJECT',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  status.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 5),

                          Text(
                            booking['subjectName']?.toString() ??
                                'Subject',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Divider(
                            height: 1,
                            color: Color(0xFFCCCCCC),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tuition Fee Rate',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),

                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: rate == null
                                          ? 'RM -'
                                          : 'RM ${double.tryParse(rate.toString())?.toStringAsFixed(2) ?? rate}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppColors.primaryPurple,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' / hour',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // SESSION INFORMATION CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F8F8),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFD6DDE3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SESSION INFORMATION',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 13),

                          // TUTOR
                          sessionInfo(
                            icon: Icons.person_outline,
                            label: 'Tutor',
                            value:
                                booking['tutorName']?.toString() ??
                                    '-',
                          ),

                          const SizedBox(height: 8),

                          // DATE
                          sessionInfo(
                            icon: Icons.calendar_month_outlined,
                            label: 'Date',
                            value: formatDate(
                              booking['bookingDate'],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // TIME
                          sessionInfo(
                            icon: Icons.access_time,
                            label: 'Time',
                            value:
                                '${formatTime(booking['startTime'])} - '
                                '${formatTime(booking['endTime'])}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // CANCEL BOOKING BUTTON
            if (canCancel)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  42, 12, 42, 28,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed:
                        isCancelling ? null : cancelBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFE84B50),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isCancelling
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'CANCEL BOOKING',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // SESSION INFORMATION ROW
  Widget sessionInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 21,
            color: Colors.black87,
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
