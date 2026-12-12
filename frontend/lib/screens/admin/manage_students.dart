
import 'package:flutter/material.dart';
import 'student_record_screen.dart';
import 'edit_student_screen.dart';
import '../../models/student_model.dart';
import '../../services/api_service.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _formFilters = [
    'All', 'Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5',
  ];

  List<Student> _students = [];

  String _searchQuery = '';
  String _selectedForm = 'All';

  bool _isLoading = true;
  bool _isAdding = false;

  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color inkDark = Color(0xFF0F172A);
  static const Color inkMuted = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // LOAD STUDENTS FROM DATABASE
  Future<void> _loadStudents() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final data = await ApiService.getAdminStudents();

      final loadedStudents = data.map((s) {
        final name = s['studentName']?.toString() ?? '';
        final form = s['formLevel']?.toString() ?? '';
        final school = s['schoolName']?.toString() ?? '';

        final parts = name.trim().split(RegExp(r'\s+'));

        final initials = parts.length > 1
            ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
            : (name.isEmpty
                ? '?'
                : name.substring(
                    0,
                    name.length >= 2 ? 2 : 1,
                  ).toUpperCase());

        return Student(
          studentID: int.parse(s['studentID'].toString()),
          code: 'STU-${s['studentID']}',
          studentName: name,
          email: s['email']?.toString() ?? '',
          phoneNo: s['phoneNo']?.toString() ?? '-',
          currentForm: form.isEmpty ? 'Not Verified' : form,
          schoolName: school.isEmpty ? '-' : school,
          registeredDate: '-',
          totalBookings: 0,
          totalPayments: 0,
          enrolledSubjects: const [],
          status: form.isEmpty || school.isEmpty
              ? 'Pending'
              : 'Active',
          initials: initials,
          avatarBgHex: 0xFFE0E7FF,
          avatarTextHex: 0xFF3730A3,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _students = loadedStudents;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showToast(
        'Failed to load students: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }

  // FILTER STUDENTS
  List<Student> get _filteredStudents {
    final q = _searchQuery.trim().toLowerCase();

    return _students.where((s) {
      final matchesForm = _selectedForm == 'All' ||
          s.currentForm == _selectedForm;

      final matchesQuery = q.isEmpty ||
          s.studentName.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q);

      return matchesForm && matchesQuery;
    }).toList();
  }

  // TOAST MESSAGE
 void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ADD STUDENT
  void _openAddStudentDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final schoolCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();

    String selectedForm = 'Form 4';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Add New Student',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                  ),
                ),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                ),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                ),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                  ),
                ),
                TextField(
                  controller: schoolCtrl,
                  decoration: const InputDecoration(
                    labelText: 'School Name',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedForm,
                  decoration: const InputDecoration(
                    labelText: 'Form',
                  ),
                  items: [
                    'Form 1',
                    'Form 2',
                    'Form 3',
                    'Form 4',
                    'Form 5',
                  ].map((f) {
                    return DropdownMenuItem(
                      value: f,
                      child: Text(f),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedForm = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isAdding
                  ? null
                  : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryIndigo,
                foregroundColor: Colors.white,
              ),
              onPressed: _isAdding
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final email = emailCtrl.text.trim();
                      final password = passwordCtrl.text;

                      if (name.isEmpty ||
                          email.isEmpty ||
                          password.isEmpty) {
                        _showToast(
                          'Please fill in name, email and password.',
                        );
                        return;
                      }

                      if (password.length < 8) {
                        _showToast(
                          'Password must be at least 8 characters.',
                        );
                        return;
                      }

                      setDialogState(() => _isAdding = true);

                      try {
                        await ApiService.addAdminStudent(
                          studentName: name,
                          email: email,
                          password: password,
                          phoneNo: phoneCtrl.text.trim().isEmpty
                              ? null
                              : phoneCtrl.text.trim(),
                          formLevel: selectedForm,
                          schoolName: schoolCtrl.text.trim().isEmpty
                              ? null
                              : schoolCtrl.text.trim(),
                        );

                        if (!mounted) return;

                        Navigator.pop(ctx);

                        await _loadStudents();

                        _showToast('Student successfully added.');
                      } catch (e) {
                        setDialogState(() => _isAdding = false);

                        _showToast(
                          e.toString().replaceFirst('Exception: ', ''),
                        );
                      }
                    },
              child: _isAdding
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
        ),
      ),
    ).then((_) {
      nameCtrl.dispose();
      emailCtrl.dispose();
      phoneCtrl.dispose();
      schoolCtrl.dispose();
      passwordCtrl.dispose();

      _isAdding = false;
    });
  }

  // DELETE STUDENT
  void _openDeleteDialog(Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Delete Student Account?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        content: Text(
          "Are you sure you want to delete '${student.studentName}' (${student.email})? You can't undo this action.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              try {
                await ApiService.deleteAdminStudent(
                  student.studentID,
                );

                if (!mounted) return;

                Navigator.pop(ctx);

                await _loadStudents();

                _showToast('Student successfully deleted.');
              } catch (e) {
                _showToast(
                  e.toString().replaceFirst('Exception: ', ''),
                );
              }
            },
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );
  }

  // STATUS COLORS
  Color _statusBg(String status) {
    switch (status) {
      case 'Pending':
        return const Color(0xFFFFEDD5);
      case 'Suspended':
        return const Color(0xFFFCE7F3);
      default:
        return const Color(0xFFDCFCE7);
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'Pending':
        return const Color(0xFFEA580C);
      case 'Suspended':
        return const Color(0xFFBE185D);
      default:
        return const Color(0xFF16A34A);
    }
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    final studentsToShow = _filteredStudents;

    return Scaffold(
      backgroundColor: bgApp,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFB8C7D6),
                          child: IconButton(
                            icon: const Icon(
                              Icons.chevron_left,
                              color: Color(0xFF4B5563),
                            ),
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                _showToast('Back to previous screen');
                              }
                            },
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C92A6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Total: ${studentsToShow.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Manage Students',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: inkDark,
                        letterSpacing: -0.3,
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search record by name or email...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13.5,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: inkMuted,
                          size: 20,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: primaryIndigo,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _formFilters.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final label = _formFilters[idx];
                          final selected = _selectedForm == label;

                          return ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedForm = label);
                            },
                            selectedColor: primaryIndigo,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : inkDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            showCheckmark: false,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    Expanded(
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: primaryIndigo,
                              ),
                            )
                          : studentsToShow.isEmpty
                              ? Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(
                                      alpha: 0.88,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text(
                                    'No student records match your filter.',
                                    style: TextStyle(
                                      color: Color(0xFF4B5563),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: studentsToShow.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final student = studentsToShow[index];

                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x0F0F172A),
                                            blurRadius: 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 26,
                                            backgroundColor: Color(
                                              student.avatarBgHex,
                                            ),
                                            child: Text(
                                              student.displayInitials,
                                              style: TextStyle(
                                                color: Color(
                                                  student.avatarTextHex,
                                                ),
                                                fontWeight: FontWeight.w500,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 14),

                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  student.studentName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14.5,
                                                    fontWeight:
                                                        FontWeight.w800,
                                                    color: inkDark,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  student.email,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    color: inkMuted,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _statusBg(
                                                      student.status,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      999,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    student.status,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: _statusFg(
                                                        student.status,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                tooltip: 'View Student Record',
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.visibility_outlined,
                                                  size: 19,
                                                  color: Color(0xFF4B5563),
                                                ),
                                                onPressed: () async {
                                                  final result =
                                                      await Navigator.push<
                                                          String>(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          StudentRecordScreen(
                                                        student: student,
                                                        onStudentUpdated: () {
                                                          _loadStudents();
                                                        },
                                                        onStudentDeleted: (id) {
                                                          _loadStudents();
                                                        },
                                                      ),
                                                    ),
                                                  );

                                                  if (!mounted) return;

                                                  if (result == 'deleted' ||
                                                      result == 'saved') {
                                                    await _loadStudents();
                                                  }
                                                },
                                              ),

                                              IconButton(
                                                tooltip: 'Edit Student Account',
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 18,
                                                  color: Color(0xFF4B5563),
                                                ),
                                                onPressed: () async {
                                                  final result =
                                                      await Navigator.push<
                                                          String>(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          EditStudentScreen(
                                                        student: student,
                                                      ),
                                                    ),
                                                  );

                                                  if (!mounted) return;

                                                  if (result == 'saved' ||
                                                      result == 'deleted') {
                                                    await _loadStudents();
                                                  }

                                                  if (result == 'saved') {
                                                    _showToast(
                                                      'Student account updated.',
                                                    );
                                                  } else if (result ==
                                                      'deleted') {
                                                    _showToast(
                                                      'Student record removed.',
                                                    );
                                                  }
                                                },
                                              ),

                                              IconButton(
                                                tooltip: 'Delete Student',
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  size: 18,
                                                  color: Color(0xFF4B5563),
                                                ),
                                                onPressed: () {
                                                  _openDeleteDialog(student);
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryIndigo,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _openAddStudentDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'ADD NEW STUDENT',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
