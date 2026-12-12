import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'subject_details.dart';

class StudentBookingScreen extends StatefulWidget {
  final int studentID;

  const StudentBookingScreen({
    super.key,
    required this.studentID,
  });

  @override
  State<StudentBookingScreen> createState() =>
      _StudentBookingScreenState();
}

class _StudentBookingScreenState extends State<StudentBookingScreen> {
  // Colours based on the supplied Browse Subject screenshot.
  static const Color backgroundColor = Color(0xFFE0EFF9);
  static const Color selectedLevelColor = Color(0xFF52758F);
  static const Color levelBorderColor = Color(0xFF52758F);
  static const Color badgeColor = Color(0xFFF7C5E5);
  static const Color badgeTextColor = Color(0xFFD00075);

  final TextEditingController searchController =
      TextEditingController();

  // These are the academic-level filters shown in the reference design.
  // Subject names, categories and tutor counts are loaded from MySQL.
  final List<String> academicLevels = const [
    'Form 1',
    'Form 2',
    'Form 3',
    'Form 4',
    'Form 5',
  ];

  String selectedLevel = '';
  String? sortOption;
  String studentFormLevel = '';
  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> subjects = [];

  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Loads subject records and tutor counts from the backend/database.
  Future<void> loadSubjects() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getStudentBookingSubjects(
        studentID: widget.studentID,
      );

      if (!mounted) return;

      final loadedSubjects =
          (result['subjects'] as List? ?? [])
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

      final returnedFormLevel =
          result['formLevel']?.toString() ?? '';

      setState(() {
        studentFormLevel = returnedFormLevel;
        subjects = loadedSubjects;

        // Start on the student's own academic level when it is one
        // of the levels available in the reference UI.
        final normalizedFormLevel = returnedFormLevel.trim();

        if (academicLevels.contains(normalizedFormLevel)) {
          selectedLevel = normalizedFormLevel;
        } else if (selectedLevel.isEmpty) {
          selectedLevel = academicLevels.first;
        }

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

 List> get filteredSubjects {
    final keyword = searchController.text.trim().toLowerCase();

    final list = subjects.where((subject) {
      final name =
          subject['subjectName']?.toString().toLowerCase() ?? '';
      final category = subject['category']?.toString().trim() ?? '';

      return category == selectedLevel.trim() &&
          name.contains(keyword);
    }).toList();

    if (sortOption == 'name_asc') {
      list.sort((a, b) {
        final nameA = (a['subjectName']?.toString() ?? '').toLowerCase();
        final nameB = (b['subjectName']?.toString() ?? '').toLowerCase();
        return nameA.compareTo(nameB);
      });
    } else if (sortOption == 'name_desc') {
      list.sort((a, b) {
        final nameA = (a['subjectName']?.toString() ?? '').toLowerCase();
        final nameB = (b['subjectName']?.toString() ?? '').toLowerCase();
        return nameB.compareTo(nameA);
      });
    } else if (sortOption == 'tutor_desc') {
      list.sort((a, b) {
        final countA =
            int.tryParse(a['tutorCount']?.toString() ?? '0') ?? 0;
        final countB =
            int.tryParse(b['tutorCount']?.toString() ?? '0') ?? 0;
        return countB.compareTo(countA);
      });
    }

    return list;
  }

  Widget buildHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 17, 16, 22),
      child: Center(
        child: Text(
          'BOOKING',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search',
            hintStyle: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: Colors.grey,
              size: 23,
            ),
            suffixIcon: searchController.text.isNotEmpty
                ? IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildAcademicLevel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 15, 12, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELECT ACADEMIC LEVEL',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 27,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: academicLevels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 5),
              itemBuilder: (context, index) {
                final level = academicLevels[index];
                final isSelected = selectedLevel == level;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedLevel = level;
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? selectedLevelColor
                          : Colors.transparent,
                      border: Border.all(
                        color: levelBorderColor,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      level,
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected
                            ? Colors.white
                            : selectedLevelColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSubjectCard(Map<String, dynamic> subject) {
  final subjectName = subject['subjectName']?.toString() ?? '';
  final category = subject['category']?.toString() ?? '';
  final subjectCode =
      int.tryParse(subject['subjectCode']?.toString() ?? '') ?? 0;
  final tutorCount =
      int.tryParse(subject['tutorCount']?.toString() ?? '0') ?? 0;
  final hasTutor = tutorCount > 0;

  return Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subjectName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            category,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: badgeTextColor,
            ),
          ),
        ),
        const Spacer(),
        Divider(
          height: 1,
          thickness: 0.8,
          color: Colors.grey.shade200,
        ),
        SizedBox(
          height: 32,
          child: InkWell(
            onTap: () {
              if (!hasTutor) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No tutors are linked to this subject yet.',
                    ),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SubjectDetailsScreen(
                    studentID: widget.studentID,
                    subjectName: subjectName,
                    category: category,
                    academicLevel: selectedLevel,
                    subjectCode: subjectCode,
                  ),
                ),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasTutor ? 'Available Tutor' : 'No Available Tutor',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: hasTutor ? Colors.green[700] : Colors.red[700],
                  ),
                ),
                if (hasTutor)
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: Colors.blue,
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

String getSubjectImage(String subjectName) {
  final name = subjectName.toLowerCase().trim();

  if (name.contains('additional mathematics')) {
    return 'assets/images/addmath.jpg';
  } else if (name.contains('mathematics')) {
    return 'assets/images/mathematics.jpg';
  } else if (name.contains('english')) {
    return 'assets/images/english.jpg';
  } else if (name.contains('physics')) {
    return 'assets/images/physics.jpg';
  } else if (name.contains('science')) {
    return 'assets/images/science.jpg';
  }

  return 'assets/images/default_subject.jpg';
}

  Widget buildSubjectGrid() {
    final filtered = filteredSubjects;

    if (filtered.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 35, horizontal: 20),
        child: Center(
          child: Text(
            'No subjects available.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      itemCount: filtered.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 9,
        mainAxisSpacing: 10,
        // Compact card proportions to match the supplied screenshot.
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        return buildSubjectCard(filtered[index]);
      },
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 42,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to load subjects.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadSubjects,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

 Widget buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Available Subjects',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          PopupMenuButton<String>(
            initialValue: sortOption,
            onSelected: (value) {
              setState(() {
                sortOption = value;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'name_asc',
                child: Text('Name (A - Z)', style: TextStyle(fontSize: 12)),
              ),
              PopupMenuItem(
                value: 'name_desc',
                child: Text('Name (Z - A)', style: TextStyle(fontSize: 12)),
              ),
              PopupMenuItem(
                value: 'tutor_desc',
                child: Text('Most Tutors', style: TextStyle(fontSize: 12)),
              ),
            ],
            child: const Row(
              children: [
                Text(
                  'Sort',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Icon(Icons.arrow_drop_down, size: 18, color: Colors.black87),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),
          buildSearchBar(),
          if (isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null)
            Expanded(child: buildError())
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: loadSubjects,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildAcademicLevel(),
                      buildSectionHeader(),
                      buildSubjectGrid(),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
