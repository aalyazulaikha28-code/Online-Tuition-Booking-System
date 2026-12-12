
import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';

class ManageBookingsScreen extends StatefulWidget {
  final int tutorID;

  const ManageBookingsScreen({
    super.key,
    required this.tutorID,
  });

  @override
  State<ManageBookingsScreen> createState() =>
      _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen> {
  static const Color primaryColor = Color(0xFF4F6F88);
  static const Color lightGreenColor = Color(0xFFFFFFFF);

  List<dynamic> allBookings = [];
  List<dynamic> filteredBookings = [];

  bool isLoading = true;
  String? errorMessage;
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  // FETCH BOOKINGS
  Future<void> _fetchBookings() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getTutorBookings(widget.tutorID);

      if (!mounted) return;

      setState(() {
        allBookings = data;
        _applyFilter();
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

  // NORMALIZE STATUS FOR DISPLAY
  String displayStatus(dynamic value) {
    final status = value?.toString().toLowerCase() ?? '';

    if (status == 'confirmed' || status == 'accepted') {
      return 'Approved';
    }

    if (status == 'cancelled') {
      return 'Rejected';
    }

    if (status.isEmpty) {
      return 'Unknown';
    }

    return status[0].toUpperCase() + status.substring(1);
  }

  // APPLY FILTER
  void _applyFilter() {
    if (selectedFilter == 'All') {
      filteredBookings = List.from(allBookings);
      return;
    }

    filteredBookings = allBookings.where((booking) {
      final status = booking['status']?.toString().toLowerCase() ?? '';

      if (selectedFilter == 'Pending') {
        return status == 'pending';
      }

      if (selectedFilter == 'Approved') {
        return status == 'confirmed' || status == 'accepted';
      }

      if (selectedFilter == 'Rejected') {
        return status == 'rejected' || status == 'cancelled';
      }

      return false;
    }).toList();
  }

  // CHANGE FILTER
  void _onFilterChanged(String filter) {
    setState(() {
      selectedFilter = filter;
      _applyFilter();
    });
  }

  // FORMAT DATE
  String formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';

    final rawDate = value.toString();
    final dateOnly = rawDate.split('T')[0];

    try {
      final date = DateTime.parse(dateOnly);

      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateOnly;
    }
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
      case 'accepted':
      case 'completed':
        return const Color(0xFF4CAF50);

      case 'pending':
        return const Color(0xFFFFA726);

      case 'rejected':
      case 'cancelled':
        return const Color(0xFFEF5350);

      default:
        return Colors.grey;
    }
  }

  // UPDATE BOOKING STATUS
  Future<void> _updateStatus(
    Map<String, dynamic> booking,
    String newStatus,
  ) async {
    try {
      final rawDate = booking['bookingDate'].toString();
      final formattedDate = rawDate.split('T')[0];

      print('BOOKING DATA: $booking');
      print('FORMATTED DATE: $formattedDate');

      await ApiService.updateBookingStatus(
        booking['studentID'],
        booking['tutorID'],
        formattedDate,
        booking['subjectCode'],
        newStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'Confirmed'
                ? 'Booking approved successfully.'
                : 'Booking rejected successfully.',
          ),
          backgroundColor: primaryColor,
        ),
      );

      _fetchBookings();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // TOTAL BOOKING CARD
  Widget buildTotalCard() {
    final title = selectedFilter == 'All'
        ? 'Total Booking'
        : 'Total $selectedFilter';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            '${filteredBookings.length}',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // FILTER BUTTON
  Widget buildFilterButton(String label) {
    final isSelected = selectedFilter == label;

    return GestureDetector(
      onTap: () => _onFilterChanged(label),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF526B78),
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // BOOKING CARD
  Widget buildBookingCard(Map<String, dynamic> booking) {
    final rawStatus = booking['status']?.toString() ?? 'Unknown';
    final status = displayStatus(rawStatus);
    final statusColor = getStatusColor(rawStatus);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 6,
      ),
      child: CustomCard(
        color: lightGreenColor,
        radius: 15,
        padding: const EdgeInsets.all(15),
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
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF244C49),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.book,
                  size: 16,
                  color: primaryColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    booking['subjectName']?.toString() ??
                        'Unknown Subject',
                    style: const TextStyle(
                      color: Color(0xFF526B78),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: primaryColor,
                ),
                const SizedBox(width: 5),
                Text(
                  formatDate(booking['bookingDate']),
                  style: const TextStyle(
                    color: Color(0xFF526B78),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 15),
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: primaryColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${formatTime(booking['startTime'])} - '
                    '${formatTime(booking['endTime'])}',
                    style: const TextStyle(
                      color: Color(0xFF526B78),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(
              height: 20,
              color: Color(0xFFD0E1DE),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (rawStatus.toLowerCase() == 'pending') ...[
                  OutlinedButton(
                    onPressed: () => _updateStatus(
                      booking,
                      'Rejected',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),

                  const SizedBox(width: 8),

                  ElevatedButton(
                    onPressed: () => _updateStatus(
                      booking,
                      'Confirmed',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ] else if (status == 'Approved')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Booking Approved',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else if (status == 'Rejected')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Booking Rejected',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 25, 20, 12),
              child: Text(
                'Booking Record',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            // TOTAL BOOKING
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildTotalCard(),
            ),

            const SizedBox(height: 20),

            // FILTER BUTTONS
            Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: 12,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    buildFilterButton('All'),
                    const SizedBox(width: 8),
                    buildFilterButton('Pending'),
                    const SizedBox(width: 8),
                    buildFilterButton('Approved'),
                    const SizedBox(width: 8),
                    buildFilterButton('Rejected'),
                  ],
                ),
              ),
            ),

            // BOOKING LIST
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    )
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Error: $errorMessage',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _fetchBookings,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : filteredBookings.isEmpty
                          ? const Center(
                              child: Text(
                                'No bookings found.',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              color: primaryColor,
                              onRefresh: _fetchBookings,
                              child: ListView.builder(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 15,
                                ),
                                itemCount: filteredBookings.length,
                                itemBuilder: (context, index) {
                                  final booking =
                                      Map<String, dynamic>.from(
                                    filteredBookings[index],
                                  );

                                  return buildBookingCard(booking);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
