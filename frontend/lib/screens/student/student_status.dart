
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_ui.dart';
import 'student_booking_details.dart';

class StudentStatusScreen extends StatefulWidget {
  final int studentID;

  const StudentStatusScreen({
    super.key,
    required this.studentID,
  });

  @override
  State<StudentStatusScreen> createState() =>
      _StudentStatusScreenState();
}

class _StudentStatusScreenState extends State<StudentStatusScreen> {
  List<Map<String, dynamic>> bookings = [];

  bool isLoading = true;
  String selectedFilter = 'All';
  String searchQuery = '';

  final TextEditingController searchController =
      TextEditingController();

  final List<String> filters = [
    'All',
    'Pending',
    'Approved',
    'Rejected',
  ];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // LOAD BOOKING STATUS
  Future<void> loadBookings() async {
    try {
      final result = await ApiService.getStudentBookingStatus(
        studentID: widget.studentID,
      );

      if (!mounted) return;

      setState(() {
        bookings = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Booking status error: $error');
    }
  }

  // DISPLAY STATUS
  String displayStatus(dynamic status) {
    if (status == 'Confirmed') return 'Approved';
    return status?.toString() ?? 'Pending';
  }

  // FILTER + SEARCH
  List<Map<String, dynamic>> get filteredBookings {
    return bookings.where((booking) {
      final status = displayStatus(
        booking['bookingStatus'],
      );

      final subjectName =
          (booking['subjectName'] ?? '').toString().toLowerCase();

      final tutorName =
          (booking['tutorName'] ?? '').toString().toLowerCase();

      final matchesFilter = selectedFilter == 'All' ||
          status == selectedFilter;

      final matchesSearch =
          subjectName.contains(searchQuery.toLowerCase()) ||
          tutorName.contains(searchQuery.toLowerCase());

      return matchesFilter && matchesSearch;
    }).toList();
  }

  // STATUS COLOUR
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

  // FORMAT DATE
  String formatDate(dynamic date) {
    if (date == null) return '-';

    final parsedDate = DateTime.parse(date.toString());

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${parsedDate.day} ${months[parsedDate.month - 1]} '
        '${parsedDate.year}';
  }

  // FORMAT TIME
  String formatTime(dynamic time) {
    if (time == null) return '-';

    final parts = time.toString().split(':');

    int hour = int.parse(parts[0]);
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';

    hour = hour % 12;
    if (hour == 0) hour = 12;

    return '$hour:$minute $period';
  }

  // VIEW BOOKING DETAILS
  void showBookingDetails(Map<String, dynamic> booking) async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => StudentBookingDetailsScreen(
        booking: booking,
      ),
    ),
  );

  if (result == true) {
    loadBookings();
  }
}

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 65,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // TITLE
          const Padding(
            padding: EdgeInsets.only(
              top: 14,
              bottom: 12,
            ),
            child: Text(
              'Booking Status',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.grey,
                    size: 21,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // FILTER BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: filters.map((filter) {
                final isSelected = selectedFilter == filter;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      child: Container(
                        height: 29,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.slateCard
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? Colors.white
                                : AppColors.slateCard,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // BOOKING CARDS
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : filteredBookings.isEmpty
                    ? Center(
                        child: Text(
                          'No booking records found.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadBookings,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(
                            left: 22,
                            right: 22,
                            bottom: 15,
                          ),
                          itemCount: filteredBookings.length,
                          itemBuilder: (context, index) {
                            final booking = filteredBookings[index];

                            final status = displayStatus(
                              booking['bookingStatus'],
                            );

                            final statusColor =
                                getStatusColor(status);

                            final rate =
                                booking['teachingRate'];

                            return Container(
                              margin: const EdgeInsets.only(
                                bottom: 18,
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                18, 14, 18, 15,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 7,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  // SUBJECT LABEL + STATUS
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
                                          letterSpacing: 0.5,
                                        ),
                                      ),

                                      Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 11,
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

                                  const SizedBox(height: 4),

                                  // SUBJECT NAME
                                  Text(
                                    booking['subjectName']?.toString() ??
                                        'Subject',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFCCCCCC),
                                  ),

                                  const SizedBox(height: 10),

                                  // TUITION FEE RATE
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
                                                color:
                                                    AppColors.primaryPurple,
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

                                  const SizedBox(height: 12),

                                  // VIEW DETAILS BUTTON
                                  SizedBox(
                                    width: double.infinity,
                                    height: 29,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        showBookingDetails(booking);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.slateCard,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text(
                                        'VIEW DETAILS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
