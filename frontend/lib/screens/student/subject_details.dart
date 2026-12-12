
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'booking_screen.dart';

class SubjectDetailsScreen extends StatefulWidget {
  final int studentID;
  final int subjectCode;
  final String subjectName;
  final String category;
  final String academicLevel;

  const SubjectDetailsScreen({
    super.key,
    required this.studentID,
    required this.subjectCode,
    required this.subjectName,
    required this.category,
    required this.academicLevel,
  });

  @override
  State<SubjectDetailsScreen> createState() =>
      _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {

  static const Color backgroundColor = Color(0xFFE0EFF9);
  static const Color primaryColor = Color(0xFF52758F);
  static const Color purpleColor = Color(0xFF5141D9);
  static const Color pinkColor = Color(0xFFF7C5E5);

  late Future<List<Map<String, dynamic>>> tutorsFuture;

  @override
  void initState() {
    super.initState();
    loadTutors();
  }

  // GET TUTORS FROM DATABASE
  void loadTutors() {
    tutorsFuture = ApiService.getTutorsBySubject(
      subjectCode: widget.subjectCode,
    );
  }

  // FORMAT QUALIFICATION
  String getQualification(Map<String, dynamic> tutor) {
    final education = tutor['education']?.toString() ?? '';
    final major = tutor['major']?.toString() ?? '';

    if (education.isEmpty && major.isEmpty) {
      return 'Qualification not provided';
    }

    if (education.isEmpty) return major;
    if (major.isEmpty) return education;

    return '$education in $major';
  }

  // FORMAT EXPERIENCE
  String getExperience(Map<String, dynamic> tutor) {
    final experience = tutor['experience']?.toString() ?? '';

    if (experience.isEmpty) {
      return 'Experience not provided';
    }

    return '$experience experience';
  }

  // FORMAT TEACHING RATE
  String getRate(Map<String, dynamic> tutor) {
    final rate = double.tryParse(
      tutor['teachingRate'].toString(),
    ) ?? 0.0;

    return 'RM${rate.toStringAsFixed(2)}/hour';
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

            const SizedBox(height: 18),

            const Text(
              'Subject Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            // SUBJECT INFORMATION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.subjectName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: pinkColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.academicLevel,
                        style: const TextStyle(
                          color: Color(0xFFD00075),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // TUTOR LIST FROM DATABASE
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: tutorsFuture,
                  builder: (context, snapshot) {

                    // LOADING
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: purpleColor,
                        ),
                      );
                    }

                    // ERROR
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 40,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Failed to load tutors.',
                              style: TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  loadTutors();
                                });
                              },
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    }

                    final tutors = snapshot.data ?? [];

                    // NO TUTORS
                    if (tutors.isEmpty) {
                      return const Center(
                        child: Text(
                          'No tutors available for this subject.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }

                    // DISPLAY TUTORS
                    return ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: tutors.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        return tutorCard(
                          tutors[index],
                          context,
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // TUTOR CARD
  Widget tutorCard(
    Map<String, dynamic> tutor,
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE5E5EE),
        ),
      ),
      child: Column(
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // PROFILE PLACEHOLDER
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8DDFC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF60418E),
                  size: 30,
                ),
              ),

              const SizedBox(width: 10),

              // TUTOR INFORMATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      tutor['tutorName']?.toString() ?? 'Unknown Tutor',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      getQualification(tutor),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF315E9B),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      getExperience(tutor),
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              // RATING PLACEHOLDER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDE0),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: Color(0xFFFFA23A),
                      size: 12,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'No rating',
                      style: TextStyle(
                        fontSize: 9,
                        color: Color(0xFFB87928),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // HOURLY RATE AND BOOKING BUTTON
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Text(
                getRate(tutor),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF572B4A),
                ),
              ),

              SizedBox(
                height: 28,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookingScreen(
                          studentID: widget.studentID,
                          tutorID: int.parse(tutor['tutorID'].toString()),
                          tutorName: tutor['tutorName']?.toString() ?? '',
                          education: tutor['education']?.toString() ?? '',
                          major: tutor['major']?.toString() ?? '',
                          experience: tutor['experience']?.toString() ?? '',
                          subjectCode: widget.subjectCode,
                          subjectName: widget.subjectName,
                          teachingRate: double.tryParse(
                            tutor['teachingRate'].toString(),
                          ) ?? 0.0,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purpleColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Booking Now',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 9,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
