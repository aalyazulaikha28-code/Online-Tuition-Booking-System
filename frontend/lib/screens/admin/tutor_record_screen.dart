import 'package:flutter/material.dart';
import '../../models/tutor_model.dart';
import 'edit_tutor_screen.dart';

class TutorRecordScreen extends StatefulWidget {
  final Tutor tutor;
  final VoidCallback? onTutorUpdated;
  final void Function(int tutorId)? onTutorDeleted;

  const TutorRecordScreen({
    super.key,
    required this.tutor,
    this.onTutorUpdated,
    this.onTutorDeleted,
  });

  @override
  State<TutorRecordScreen> createState() => _TutorRecordScreenState();
}

class _TutorRecordScreenState extends State<TutorRecordScreen> {
  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color slateCard = Color(0xFF465C71);
  static const Color slateChip = Color(0xFF3A4E61);
  static const Color inkDark = Color(0xFF0F172A);
  static const Color inkMuted = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final tutor = widget.tutor;
    final isActive = tutor.status == 'Active';

    return Scaffold(
      backgroundColor: bgApp,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                      'Tutor Record',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: inkDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kad Profil Utama (Gelap)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: slateCard,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140F172A),
                            blurRadius: 14,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: Color(tutor.avatarBgHex),
                                child: Text(
                                  tutor.displayInitials,
                                  style: TextStyle(
                                    color: Color(tutor.avatarTextHex),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tutor.tutorName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tutor.email,
                                      style: const TextStyle(
                                        color: Color(0xFFD6E0EA),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? const Color(0xFFDCFCE7)
                                                : const Color(0xFFFFEDD5),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            tutor.status,
                                            style: TextStyle(
                                              color: isActive
                                                  ? const Color(0xFF16A34A)
                                                  : const Color(0xFFEA580C),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'ID: ${tutor.code}',
                                          style: const TextStyle(
                                            color: Color(0xFFD6E0EA),
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(color: Color(0x33FFFFFF), height: 1),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  label: 'Students',
                                  value: '${tutor.studentsTaught} Taught',
                                  valueColor: const Color(0xFF818CF8),
                                  bgColor: slateChip,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatTile(
                                  label: 'Hourly Rate',
                                  value: tutor.formattedHourlyRate,
                                  valueColor: const Color(0xFF4ADE80),
                                  bgColor: slateChip,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatTile(
                                  label: 'Rating',
                                  value: '${tutor.rating.toStringAsFixed(1)} ⭐',
                                  valueColor: const Color(0xFFFACC15),
                                  bgColor: slateChip,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kad Academic Qualification
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D0F172A),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.school, size: 19, color: inkDark),
                              SizedBox(width: 8),
                              Text(
                                'Academic Qualification',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F766E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Color(0xFFE2E8F0), height: 1),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Phone Number',
                                      style: TextStyle(fontSize: 11.5, color: inkMuted),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tutor.phoneNo,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: inkDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Registered Date',
                                      style: TextStyle(fontSize: 11.5, color: inkMuted),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tutor.registeredDate,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: inkDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Degree / Institution',
                            style: TextStyle(fontSize: 11.5, color: inkMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tutor.qualification,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: inkDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kad Teaching Subjects
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D0F172A),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.menu_book_outlined, size: 18, color: inkDark),
                              SizedBox(width: 8),
                              Text(
                                'Teaching Subjects',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: inkDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Color(0xFFE2E8F0), height: 1),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: tutor.teachingSubjects
                                .map(
                                  (subj) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3E8FF),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFA855F7)),
                                    ),
                                    child: Text(
                                      subj,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF7E22CE),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kad Weekly Availability
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D0F172A),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.calendar_today_outlined, size: 17, color: inkDark),
                              SizedBox(width: 8),
                              Text(
                                'Weekly Availability',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: inkDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Color(0xFFE2E8F0), height: 1),
                          const SizedBox(height: 10),
                          ...tutor.weeklyAvailability.entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: inkMuted,
                                    ),
                                  ),
                                  Text(
                                    entry.value,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: inkDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    SizedBox(
                      height: 46,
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
                              builder: (_) => EditTutorScreen(tutor: tutor),
                            ),
                          );
                          if (!mounted) return;
                          if (result == 'saved') {
                            setState(() {});
                            widget.onTutorUpdated?.call();
                          } else if (result == 'deleted') {
                            widget.onTutorDeleted?.call(tutor.tutorID);
                            Navigator.pop(context, 'deleted');
                          }
                        },
                        child: const Text(
                          'EDIT TUTOR ACCOUNT',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2DFDC),
                          foregroundColor: const Color(0xFF6B7280),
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
          ],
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
              color: Color(0xFFCBD5E1),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}