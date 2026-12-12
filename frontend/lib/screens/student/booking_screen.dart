
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class BookingScreen extends StatefulWidget {
  final int studentID;
  final int tutorID;
  final String tutorName;
  final String education;
  final String major;
  final String experience;
  final int subjectCode;
  final String subjectName;
  final double teachingRate;

  const BookingScreen({
    super.key,
    required this.studentID,
    required this.tutorID,
    required this.tutorName,
    required this.education,
    required this.major,
    required this.experience,
    required this.subjectCode,
    required this.subjectName,
    required this.teachingRate,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const Color backgroundColor = Color(0xFFE0EFF9);
  static const Color primaryColor = Color(0xFF52758F);
  static const Color purpleColor = Color(0xFF5141D9);
  static const Color pinkColor = Color(0xFFF7C5E5);

  late Future<List<Map<String, dynamic>>> slotsFuture;
  late Future<List<Map<String, dynamic>>> ratingsFuture;

  Map<String, dynamic>? selectedSlot;
  bool isBooking = false;

  @override
  void initState() {
    super.initState();
    loadBookingData();
  }

  // LOAD AVAILABILITY AND RATINGS
  void loadBookingData() {
    slotsFuture = ApiService.getAvailableSlots(
      tutorID: widget.tutorID,
      subjectCode: widget.subjectCode,
    );

    ratingsFuture = ApiService.getTutorRatingsBySubject(
      tutorID: widget.tutorID,
      subjectCode: widget.subjectCode,
    );
  }

  // FORMAT DATE: Thursday, 10 Dec
  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());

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
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${date.day} ${months[date.month - 1]}';
  } catch (e) {
    return value.toString();
  }
}

// FORMAT TIME: 10:00 AM
String formatTime(dynamic value) {
  if (value == null) return '-';

  try {
    final parts = value.toString().split(':');

    int hour = int.parse(parts[0]);
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:$minute $period';
  } catch (e) {
    return value.toString();
  }
}

  // SHOW MESSAGE
  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryColor,
      ),
    );
  }

  // CONFIRM BOOKING
  Future<void> confirmBooking() async {
    if (selectedSlot == null || isBooking) return;

    setState(() {
      isBooking = true;
    });

    try {
      final result = await ApiService.createBooking(
        studentID: widget.studentID,
        tutorID: widget.tutorID,
        subjectCode: widget.subjectCode,
        availabilityID: int.parse(
          selectedSlot!['availabilityID'].toString(),
        ),
      );

      if (!mounted) return;

      showMessage(
        result['message']?.toString() ??
            'Booking created successfully.',
      );

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );

      // Reload availability in case the slot was booked
      setState(() {
        loadBookingData();
        selectedSlot = null;
      });

    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: Column(
          children: [

            // BACK BUTTON
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB7C6D0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF657985),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Book Your Tutor',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 16),

            // MAIN CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // TUTOR INFORMATION
                    tutorInformationCard(),

                    const SizedBox(height: 18),

                    // AVAILABLE SLOTS
                    const Text(
                      'Available Time Slots',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    availableSlotsSection(),

                    const SizedBox(height: 20),

                    // TUTOR FEEDBACK
                    const Text(
                      'Student Feedback',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ratingsSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // CONFIRM BOOKING BUTTON
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed:
                      selectedSlot == null || isBooking
                          ? null
                          : confirmBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purpleColor,
                    disabledBackgroundColor: Colors.grey.shade400,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isBooking
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Confirm Booking',
                          style: TextStyle(
                            fontSize: 14,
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

  // TUTOR INFORMATION CARD
  Widget tutorInformationCard() {
    final qualification = [
      widget.education,
      widget.major,
    ].where((value) => value.trim().isNotEmpty).join(' in ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8DDFC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF60418E),
                  size: 32,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.tutorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      qualification.isEmpty
                          ? 'Qualification not provided'
                          : qualification,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF315E9B),
                      ),
                    ),

                    Text(
                      widget.experience.isEmpty
                          ? 'Experience not provided'
                          : '${widget.experience} experience',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          informationRow(
            Icons.menu_book,
            'Subject',
            widget.subjectName,
          ),

          const SizedBox(height: 10),

          informationRow(
            Icons.payments_outlined,
            'Teaching Rate',
            'RM${widget.teachingRate.toStringAsFixed(2)}/hour',
          ),
        ],
      ),
    );
  }

  // INFORMATION ROW
  Widget informationRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: primaryColor,
        ),

        const SizedBox(width: 8),

        Text(
          '$label:',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        const SizedBox(width: 5),

        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

 
// AVAILABLE SLOTS SECTION
Widget availableSlotsSection() {
  return FutureBuilder<List<Map<String, dynamic>>>(
    future: slotsFuture,
    builder: (context, snapshot) {

      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(
            color: purpleColor,
          ),
        );
      }

      if (snapshot.hasError) {
        return errorMessage('Failed to load available slots.');
      }

      final slots = snapshot.data ?? [];

      if (slots.isEmpty) {
        return emptyMessage(
          'No available time slots for this tutor.',
        );
      }

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: slots.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          mainAxisExtent: 76,
        ),
        itemBuilder: (context, index) {
          final slot = slots[index];

          final isSelected =
              selectedSlot?['availabilityID'].toString() ==
              slot['availabilityID'].toString();

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedSlot = slot;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE8E2FF)
                    : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? purpleColor
                      : const Color(0xFFDCE3E9),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatDate(slot['availableDate']),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF315E9B),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${formatTime(slot['startTime'])} - '
                          '${formatTime(slot['endTime'])}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color.fromARGB(221, 51, 51, 51),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected
                        ? purpleColor
                        : Colors.grey,
                    size: 18,
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}


  // RATINGS SECTION
  Widget ratingsSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ratingsFuture,
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: purpleColor,
            ),
          );
        }

        if (snapshot.hasError) {
          return errorMessage('Failed to load student feedback.');
        }

        final ratings = snapshot.data ?? [];

        if (ratings.isEmpty) {
          return emptyMessage('No student feedback available yet.');
        }

        return Column(
          children: ratings.map((rating) {
            final score = double.tryParse(
              rating['score']?.toString() ?? '',
            ) ?? 0.0;

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 18,
                        color: primaryColor,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          rating['studentName']?.toString() ??
                              'Student',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFA23A),
                        size: 16,
                      ),

                      Text(
                        score.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  if (rating['comment'] != null &&
                      rating['comment'].toString().trim().isNotEmpty) ...[
                    const SizedBox(height: 10),

                    Text(
                      rating['comment'].toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],

                  if (rating['ratingDate'] != null) ...[
                    const SizedBox(height: 8),

                    Text(
                      formatDate(rating['ratingDate']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // EMPTY MESSAGE
  Widget emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
    );
  }

  // ERROR MESSAGE
  Widget errorMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.red,
        ),
      ),
    );
  }
}
