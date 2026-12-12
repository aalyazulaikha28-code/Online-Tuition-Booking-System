
import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';
import 'add_availability.dart';
import 'edit_availability.dart';

class ManageAvailabilityScreen extends StatefulWidget {
  final int tutorID;

  const ManageAvailabilityScreen({
    super.key,
    required this.tutorID,
  });

  @override
  State<ManageAvailabilityScreen> createState() =>
      _ManageAvailabilityScreenState();
}

class _ManageAvailabilityScreenState
    extends State<ManageAvailabilityScreen> {

  final Color primaryColor = const Color(0xFF4F6F88);
  final Color backgroundColor = const Color(0xFFE3EBFA);

  final List<Color> sessionColors = [
    const Color(0xFFFCE8F2),
    const Color(0xFFF7FBE5),
  ];

  final List<Color> accentColors = [
    const Color(0xFFD45BA8),
    const Color(0xFFC6CE48),
  ];

  List<dynamic> availabilities = [];
  List<dynamic> bookings = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getTutorAvailability(widget.tutorID),
        ApiService.getTutorBookings(widget.tutorID),
      ]);

      if (!mounted) return;

      setState(() {
        availabilities = results[0];
        bookings = results[1];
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

  // Convert UTC date into device local date.
  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    try {
      return DateTime.parse(value.toString()).toLocal();
    } catch (_) {
      return null;
    }
  }

  String _formatDate(dynamic value) {
    final date = _parseDate(value);

    if (date == null) return 'Date unavailable';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];

    return '${days[date.weekday - 1]}, '
        '${date.day} ${months[date.month - 1]}';
  }

  String _formatToday() {
    final now = DateTime.now();

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];

    return '${days[now.weekday - 1]}, '
        '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _formatTime(dynamic value) {
    if (value == null) return '--';

    final parts = value.toString().split(':');

    if (parts.length < 2) return value.toString();

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '${displayHour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _getBookingDateTime(dynamic date, dynamic time) {
    return '${_formatTime(time)}';
  }

  List<dynamic> get upcomingBookings {
    final today = DateTime.now();

    final upcoming = bookings.where((item) {
      final date = _parseDate(item['bookingDate']);

      if (date == null) return false;

      final bookingDay = DateTime(date.year, date.month, date.day);
      final todayDate = DateTime(today.year, today.month, today.day);

      return !bookingDay.isBefore(todayDate);
    }).toList();

    upcoming.sort((a, b) {
      final dateA = _parseDate(a['bookingDate']);
      final dateB = _parseDate(b['bookingDate']);

      if (dateA == null || dateB == null) return 0;

      final dateComparison = dateA.compareTo(dateB);

      if (dateComparison != 0) return dateComparison;

      return (a['startTime'] ?? '')
          .toString()
          .compareTo((b['startTime'] ?? '').toString());
    });

    return upcoming;
  }

  // UPCOMING SESSION CARD
  Widget _buildUpcomingSession(
    Map<String, dynamic> item,
    int index,
  ) {
    final colorIndex = index % sessionColors.length;
    final date = _formatDate(item['bookingDate']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 42,
            child: Column(
              children: [
                Text(
                  _formatTime(item['startTime']),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: sessionColors[colorIndex],
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: accentColors[colorIndex].withOpacity(0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 65,
                    decoration: BoxDecoration(
                      color: accentColors[colorIndex],
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sessionInfo(
                          'Student',
                          item['studentName'] ?? 'Unknown Student',
                        ),

                        _sessionInfo(
                          'Subject',
                          '${item['subjectName'] ?? 'Unknown'} '
                          '(${item['subjectCode']})',
                        ),

                        _sessionInfo('Date', date),

                        const SizedBox(height: 5),

                        Text(
                          '${_formatTime(item['startTime'])} - '
                          '${_formatTime(item['endTime'])}',
                          style: TextStyle(
                            fontSize: 12,
                            color: accentColors[colorIndex],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessionInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[700],
          ),
          children: [
            TextSpan(text: '$label: '),
            TextSpan(
              text: value,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // AVAILABLE SLOT CARD
  Widget _buildAvailabilityCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['subjectName'] ?? item['subjectCode']}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _formatDate(item['availableDate']),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '${_formatTime(item['startTime'])} - '
                  '${_formatTime(item['endTime'])}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: Colors.grey,
            ),
            onPressed: () {
              _openEditAvailability(item);
            },
          ),

          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline,
              size: 19,
              color: Colors.grey,
            ),
            onPressed: () {
              _confirmDelete(
                int.parse(item['availabilityID'].toString()),
              );
            },
          ),
        ],
      ),
    );
  }

  // ADD BUTTON
Future<void> _openAddAvailability() async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddAvailabilityScreen(
        tutorID: widget.tutorID,
      ),
    ),
  );

  if (result == true && mounted) {
    _loadData();
  }
}

  // EDIT BUTTON
  Future<void> _openEditAvailability(
    Map<String, dynamic> item,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditAvailabilityScreen(
          availability: item,
        ),
      ),
    );

    if (result == true && mounted) {
      _loadData();
    }
  }

  // DELETE CONFIRMATION
  Future<void> _confirmDelete(int availabilityID) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delete Availability?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this available slot?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteTutorAvailability(availabilityID);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Availability deleted successfully.'),
        ),
      );

      _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot delete this slot. It may already be booked.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Error: $errorMessage',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        18, 18, 18, 25,
                      ),
                      children: [

                        // PAGE TITLE
                        const Text(
                          'My Schedules',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          _formatToday(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // UPCOMING SESSIONS
                        Text(
                          'Next Upcoming Session',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (upcomingBookings.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              'No upcoming sessions.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          )
                        else
                          ...upcomingBookings.asMap().entries.map(
                            (entry) {
                              return _buildUpcomingSession(
                                Map<String, dynamic>.from(entry.value),
                                entry.key,
                              );
                            },
                          ),

                        const SizedBox(height: 15),

                        // SLOT AVAILABLE CONTAINER
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              // SECTION TITLE + ADD BUTTON
                              Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Color(0xFFF39A43),
                                    size: 17,
                                  ),

                                  const SizedBox(width: 7),

                                  const Expanded(
                                    child: Text(
                                      'SLOT AVAILABLE',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    height: 27,
                                    child: ElevatedButton(
                                      onPressed: _openAddAvailability,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF168BE5),
                                        foregroundColor: Colors.white,
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      child: const Text(
                                        'ADD +',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // AVAILABLE SLOTS
                              if (availabilities.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 25,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'No available slots yet.',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ...availabilities.map((item) {
                                  return _buildAvailabilityCard(
                                    Map<String, dynamic>.from(item),
                                  );
                                }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
