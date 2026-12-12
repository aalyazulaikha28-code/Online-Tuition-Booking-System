import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import 'edit_student_screen.dart';

class StudentRecordScreen extends StatefulWidget {
  final Student student;
  final VoidCallback? onStudentUpdated;
  final ValueChanged<int>? onStudentDeleted;

  const StudentRecordScreen({
    super.key,
    required this.student,
    this.onStudentUpdated,
    this.onStudentDeleted,
  });

  @override
  State<StudentRecordScreen> createState() => _StudentRecordScreenState();
}

class _StudentRecordScreenState extends State<StudentRecordScreen> {
  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color slateHeader = Color(0xFF475B6E);
  static const Color slateStatBox = Color(0xFF334454);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color inkDark = Color(0xFF0F172A);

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

  @override
  Widget build(BuildContext context) {
    final student = widget.student;

    return Scaffold(
      backgroundColor: bgApp,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Back Button
              Align(
                alignment: Alignment.centerLeft,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFB8C7D6),
                  child: IconButton(
                    icon: const Icon(Icons.chevron_left, color: Color(0xFF4B5563)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Student Record',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: inkDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // Dark Slate Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: slateHeader,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0F172A),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Color(student.avatarBgHex),
                          child: Text(
                            student.displayInitials,
                            style: TextStyle(
                              color: Color(student.avatarTextHex),
                              fontWeight: FontWeight.w700,
                              fontSize: 19,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.studentName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                student.email,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusBg(student.status),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      student.status,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: _statusFg(student.status),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'ID: ${student.code}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFE2E8F0),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3 Stat Tiles: Level, Total Bookings, Payments
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'Level',
                            value: student.currentForm,
                            valueColor: Colors.white,
                            bgColor: slateStatBox,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Total Bookings',
                            value: '${student.totalBookings} Sessions',
                            valueColor: const Color(0xFF4ADE80),
                            bgColor: slateStatBox,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Payments',
                            value: 'RM ${student.totalPayments.toStringAsFixed(0)}',
                            valueColor: const Color(0xFFFBBF24),
                            bgColor: slateStatBox,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Personal Information Card
              Container(
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.badge_outlined, size: 19, color: inkDark),
                        SizedBox(width: 8),
                        Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: inkDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoField(
                            label: 'Phone Number',
                            value: student.phoneNo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoField(
                            label: 'Registered Date',
                            value: student.registeredDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _InfoField(
                      label: 'School Name',
                      value: student.schoolName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Enrolled Subjects Card
              Container(
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.menu_book_outlined, size: 19, color: inkDark),
                        SizedBox(width: 8),
                        Text(
                          'Enrolled Subjects',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: inkDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: student.enrolledSubjects.map((subject) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFC4B5FD)),
                          ),
                          child: Text(
                            subject,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF5B21B6),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Primary Button: EDIT STUDENT ACCOUNT
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryIndigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final result = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditStudentScreen(student: student),
                      ),
                    );
                    if (!mounted) return;
                    if (result == 'saved') {
                      setState(() {});
                      widget.onStudentUpdated?.call();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Student account updated.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else if (result == 'deleted') {
                      widget.onStudentDeleted?.call(student.studentID);
                      Navigator.pop(context, 'deleted');
                    }
                  },
                  child: const Text(
                    'EDIT STUDENT ACCOUNT',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Secondary Button: BACK
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE2E8F0),
                    foregroundColor: const Color(0xFF334155),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'BACK',
                    style: TextStyle(
                      fontSize: 13,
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
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color bgColor;

  const _StatTile({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFFCBD5E1),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoField extends StatelessWidget {
  final String label;
  final String value;

  const _InfoField({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}