import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';

class ManageSubjectsScreen extends StatefulWidget {
  final int tutorID;

  const ManageSubjectsScreen({
    super.key,
    required this.tutorID,
  });

  @override
  State<ManageSubjectsScreen> createState() =>
      _ManageSubjectsScreenState();
}

class _ManageSubjectsScreenState extends State<ManageSubjectsScreen> {
  static const Color primaryColor = Color(0xFF4F6F88);
  static const Color lightBackground = Color(0xFFE3EBFA);
  static const Color lightGrey = Color(0xFFF5F5F5);

  List<dynamic> subjects = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchSubjects();
  }

  // GET TUTOR SUBJECTS
  Future<void> _fetchSubjects() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await ApiService.getTutorSubjects(widget.tutorID);

      if (!mounted) return;

      setState(() {
        subjects = data;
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

  // GET FORM / LEVEL LABEL
String? _getFormLabel(Map<String, dynamic> subject) {
  final value = subject['category'] ??
      subject['formLevel'] ??
      subject['form'] ??
      subject['educationLevel'] ??
      subject['level'];

  if (value == null || value.toString().trim().isEmpty) {
    return null;
  }

  final text = value.toString().trim();

  return text.toLowerCase().startsWith('form')
      ? text
      : 'Form $text';
}

  
// ADD SUBJECT
Future<void> _addSubject() async {
  List<dynamic> allSubjects = [];

  try {
    allSubjects = await ApiService.getAllSubjects();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load subjects: $e')),
    );
    return;
  }

  if (!mounted) return;

  if (allSubjects.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No subjects available. Please contact Admin.'),
      ),
    );
    return;
  }

  String? selectedSubjectCode;
  final rateController = TextEditingController();
  final searchController = TextEditingController();
  bool isSaving = false;

  // Exclude subjects already added by this tutor.
  final existingCodes = subjects
      .map((subject) => subject['subjectCode'].toString())
      .toSet();

  final availableSubjects = allSubjects.where((subject) {
    return !existingCodes.contains(
      subject['subjectCode'].toString(),
    );
  }).toList();

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final searchText = searchController.text.toLowerCase();

          final filteredSubjects = availableSubjects.where((subject) {
            final name =
                subject['subjectName'].toString().toLowerCase();
            final code =
                subject['subjectCode'].toString().toLowerCase();
            final category =
                (subject['category'] ?? '').toString().toLowerCase();

            return name.contains(searchText) ||
                code.contains(searchText) ||
                category.contains(searchText);
          }).toList();

          // Group subjects by category / form.
          final Map<String, List<dynamic>> groupedSubjects = {};

          for (final subject in filteredSubjects) {
            final category =
                (subject['category'] ?? 'Others').toString();

            groupedSubjects.putIfAbsent(category, () => []);
            groupedSubjects[category]!.add(subject);
          }

          final sortedCategories = groupedSubjects.keys.toList()
            ..sort();

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text(
              'Add New Teaching Subject',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            content: SizedBox(
              width: 400,
              height: 460,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: searchController,
                    onChanged: (_) {
                      setDialogState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Search subject...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'AVAILABLE SUBJECTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Expanded(
                    child: filteredSubjects.isEmpty
                        ? const Center(
                            child: Text('No subjects found.'),
                          )
                        : ListView(
                            children: sortedCategories.map((category) {
                              final subjects =
                                  groupedSubjects[category]!;

                              return Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      category.toLowerCase().startsWith(
                                              'form')
                                          ? category
                                          : 'Form $category',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),

                                  ...subjects.map((subject) {
                                    final code =
                                        subject['subjectCode'].toString();
                                    final isSelected =
                                        selectedSubjectCode == code;

                                    return InkWell(
                                      onTap: () {
                                        setDialogState(() {
                                          selectedSubjectCode = code;
                                        });
                                      },
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        padding:
                                            const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? primaryColor.withValues(
                                                  alpha: 0.10,
                                                )
                                              : const Color(0xFFF7F8FA),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isSelected
                                                ? primaryColor
                                                : Colors.grey.shade200,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              isSelected
                                                  ? Icons
                                                      .radio_button_checked
                                                  : Icons
                                                      .radio_button_unchecked,
                                              color: primaryColor,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    subject['subjectName']
                                                        .toString(),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    'Subject Code: $code',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: Colors
                                                          .grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              );
                            }).toList(),
                          ),
                  ),

                  const Divider(),

                  TextField(
                    controller: rateController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Rate per hour (RM)',
                      prefixText: 'RM ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                        final rate =
                            double.tryParse(rateController.text);

                        if (selectedSubjectCode == null ||
                            rate == null ||
                            rate <= 0) {
                          ScaffoldMessenger.of(dialogContext)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please select a subject and enter a valid rate.',
                              ),
                            ),
                          );
                          return;
                        }

                        setDialogState(() => isSaving = true);

                        try {
                          await ApiService.addTutorSubject(
                            widget.tutorID,
                            selectedSubjectCode!,
                            rate,
                          );

                          if (!dialogContext.mounted) return;

                          Navigator.pop(dialogContext);

                          if (!mounted) return;

                          ScaffoldMessenger.of(this.context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Subject added successfully!',
                              ),
                            ),
                          );

                          _fetchSubjects();
                        } catch (e) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() => isSaving = false);

                          ScaffoldMessenger.of(dialogContext)
                              .showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );

  rateController.dispose();
  searchController.dispose();
}


  // EDIT SUBJECT RATE
  void _showEditDialog(Map<String, dynamic> subject) {
    final rateController = TextEditingController(
      text: subject['teachingRate'].toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Edit Teaching Rate',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: rateController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'New Rate (RM)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (rateController.text.isEmpty) return;

                try {
                  await ApiService.updateTutorSubject(
                    widget.tutorID,
                    subject['subjectCode'].toString(),
                    double.parse(rateController.text),
                  );

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Rate updated successfully!'),
                    ),
                  );

                  _fetchSubjects();
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).then((_) => rateController.dispose());
  }

  // DELETE SUBJECT
  void _confirmDelete(Map<String, dynamic> subject) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Subject',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete ${subject['subjectName']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await ApiService.deleteTutorSubject(
                    widget.tutorID,
                    subject['subjectCode'].toString(),
                  );

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Subject deleted successfully!'),
                    ),
                  );

                  _fetchSubjects();
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // SUBJECT CARD
  Widget _buildSubjectCard(Map<String, dynamic> subject) {
    final formLabel = _getFormLabel(subject);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BADGES AND ACTION BUTTONS
          Row(
            children: [
              if (formLabel != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9C9F5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF9C55B5),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    formLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF713A8A),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE1FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  subject['subjectCode'].toString(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF424A9A),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 30,
                height: 30,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: Colors.grey,
                  ),
                  onPressed: () => _showEditDialog(subject),
                ),
              ),
              const SizedBox(width: 5),
              SizedBox(
                width: 30,
                height: 30,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 19,
                    color: Colors.grey,
                  ),
                  onPressed: () => _confirmDelete(subject),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // SUBJECT INFORMATION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: lightGrey,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject['subjectName']?.toString() ??
                      subject['subjectCode']?.toString() ??
                      'Unknown Subject',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 5),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    children: [
                      TextSpan(
                        text: 'RM ${subject['teachingRate']}',
                        style: const TextStyle(
                          color: Color(0xFF2196D2),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: ' / hour'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOTAL SUBJECT CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Teaching Subject',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      '${subjects.length}',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 23),

              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text(
                  'MY TEACHING SUBJECT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    letterSpacing: 0.3,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // SUBJECT LIST
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: primaryColor,
                        ),
                      )
                    : errorMessage != null
                        ? Center(
                            child: Text(
                              'Error: $errorMessage',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                          )
                        : RefreshIndicator(
                            color: primaryColor,
                            onRefresh: _fetchSubjects,
                            child: subjects.isEmpty
                                ? ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: const [
                                      SizedBox(height: 100),
                                      Center(
                                        child: Text(
                                          'No teaching subjects added yet.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.only(bottom: 10),
                                    itemCount: subjects.length,
                                    itemBuilder: (context, index) {
                                      return _buildSubjectCard(
                                        Map<String, dynamic>.from(
                                          subjects[index],
                                        ),
                                      );
                                    },
                                  ),
                          ),
              ),

              const SizedBox(height: 10),

              // ADD SUBJECT BUTTON
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: _addSubject,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'ADD NEW TEACHING SUBJECT',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
