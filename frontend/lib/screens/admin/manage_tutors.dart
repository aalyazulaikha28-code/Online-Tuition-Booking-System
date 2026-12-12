import 'package:flutter/material.dart';
import 'tutor_record_screen.dart';
import 'edit_tutor_screen.dart';
import '../../models/tutor_model.dart';
import '../../services/api_service.dart';

class ManageTutorsScreen extends StatefulWidget {
  const ManageTutorsScreen({super.key});

  @override
  State<ManageTutorsScreen> createState() => _ManageTutorsScreenState();
}

class _ManageTutorsScreenState extends State<ManageTutorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Tutor> _tutors = [];
  String _searchQuery = '';

  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color inkDark = Color(0xFF0F172A);
  static const Color inkMuted = Color(0xFF6B7280);

bool _isLoading = true;

@override
void initState() {
  super.initState();
  _loadTutors();
}

Future<void> _loadTutors() async {
  try {
    final data = await ApiService.getAdminTutors();
    if (!mounted) return;

    setState(() {
      _tutors = data.map((t) {
        final name = t['tutorName'] ?? '';
        final parts = name.trim().split(RegExp(r'\s+'));

        return Tutor(
          tutorID: t['tutorID'],
          code: 'TUT-${t['tutorID']}',
          tutorName: name,
          email: t['email'] ?? '',
          phoneNo: t['phoneNo'] ?? '-',
          qualification: [t['education'], t['university'], t['major']]
              .where((v) => v != null && v.toString().isNotEmpty)
              .join(', '),
          registeredDate: '-',
          studentsTaught: 0,
          hourlyRate: 0,
          rating: 0,
          teachingSubjects: [],
          weeklyAvailability: {},
          status: 'Active',
          initials: parts.length > 1
              ? '${parts.first[0]}${parts.last[0]}'
              : name.substring(0, name.length >= 2 ? 2 : 1),
          avatarBgHex: 0xFFE0E7FF,
          avatarTextHex: 0xFF3730A3,
        );
      }).toList();
      _isLoading = false;
    });
  } catch (e) {
    if (!mounted) return;
    setState(() => _isLoading = false);
    _showToast(e.toString());
  }
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Tutor> get _filteredTutors {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _tutors;
    return _tutors
        .where(
          (t) =>
              t.tutorName.toLowerCase().contains(q) ||
              t.email.toLowerCase().contains(q),
        )
        .toList();
  }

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

  void _openAddTutorDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final qualCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '45');
    String selectedStatus = 'Active';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Add New Tutor',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                TextField(
                  controller: qualCtrl,
                  decoration: const InputDecoration(labelText: 'Qualification / Institution'),
                ),
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Hourly Rate (RM)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const ['Active', 'Pending']
                      .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedStatus = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryIndigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final email = emailCtrl.text.trim();
                if (name.isEmpty || email.isEmpty) {
                  _showToast('Please enter at least name and email.');
                  return;
                }

                final nextId = _tutors.isEmpty
                    ? 1
                    : _tutors
                            .map((e) => e.tutorID)
                            .reduce((a, b) => a > b ? a : b) +
                        1;
                final parts = name.split(RegExp(r'\s+'));
                final initials = parts.length == 1
                    ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase()
                    : '${parts.first[0]}${parts.last[0]}'.toUpperCase();
                final parsedRate = double.tryParse(rateCtrl.text.trim()) ?? 45;

                setState(() {
                  _tutors.add(
                    Tutor(
                      tutorID: nextId,
                      code: 'TUT-2026-${nextId.toString().padLeft(3, '0')}',
                      tutorName: name,
                      email: email,
                      phoneNo: phoneCtrl.text.trim().isEmpty ? '-' : phoneCtrl.text.trim(),
                      qualification: qualCtrl.text.trim().isEmpty
                          ? 'B.Sc. (Hons), UniSZA'
                          : qualCtrl.text.trim(),
                      registeredDate: '27 November 2026',
                      studentsTaught: 0,
                      hourlyRate: parsedRate,
                      rating: 5.0,
                      teachingSubjects: const ['Mathematics'],
                      weeklyAvailability: const {
                        'Mon & Wed :': '8:00 PM - 10:00 PM',
                      },
                      status: selectedStatus,
                      initials: initials,
                      avatarBgHex: 0xFFE0E7FF,
                      avatarTextHex: 0xFF3730A3,
                    ),
                  );
                });

                Navigator.pop(ctx);
                _showToast('New tutor added.');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openDeleteDialog(Tutor tutor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Tutor Account?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          "Are you sure you want to delete '${tutor.tutorName}' (${tutor.email})? You can't undo this action.",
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
                await ApiService.deleteAdminTutor(tutor.tutorID);

                if (!mounted) return;

                Navigator.pop(ctx);
                await _loadTutors();
                _showToast('Tutor deleted successfully.');
              } catch (e) {
                if (ctx.mounted) Navigator.pop(ctx);
                _showToast(e.toString());
              }
            },
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );
  }

  Color _statusBg(String status) {
    return status == 'Pending' ? const Color(0xFFFFEDD5) : const Color(0xFFDCFCE7);
  }

  Color _statusFg(String status) {
    return status == 'Pending' ? const Color(0xFFEA580C) : const Color(0xFF16A34A);
  }

  @override
  Widget build(BuildContext context) {
    final tutorsToShow = _filteredTutors;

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
                            icon: const Icon(Icons.chevron_left, color: Color(0xFF4B5563)),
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C92A6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Total: ${tutorsToShow.length}',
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
                      'Manage Tutors',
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
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search record by name or email...',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13.5),
                        prefixIcon: const Icon(Icons.search, color: inkMuted, size: 20),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: primaryIndigo),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: tutorsToShow.isEmpty
                          ? Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                'No tutor records match your search.',
                                style: TextStyle(color: Color(0xFF4B5563), fontSize: 13.5),
                              ),
                            )
                          : ListView.separated(
                              itemCount: tutorsToShow.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final tutor = tutorsToShow[index];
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
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w800,
                                                color: inkDark,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              tutor.email,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: inkMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _statusBg(tutor.status),
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                tutor.status,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: _statusFg(tutor.status),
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
                                            tooltip: 'View Tutor Record',
                                            visualDensity: VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.visibility_outlined,
                                              size: 19,
                                              color: Color(0xFF4B5563),
                                            ),
                                            onPressed: () async {
                                              final result = await Navigator.push<String>(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => TutorRecordScreen(
                                                    tutor: tutor,
                                                    onTutorUpdated: () => setState(() {}),
                                                    onTutorDeleted: (id) {
                                                      setState(() {
                                                        _tutors.removeWhere(
                                                          (item) => item.tutorID == id,
                                                        );
                                                      });
                                                    },
                                                  ),
                                                ),
                                              );
                                              if (!mounted) return;
                                              if (result == 'deleted') {
                                                setState(() {
                                                  _tutors.removeWhere(
                                                    (item) => item.tutorID == tutor.tutorID,
                                                  );
                                                });
                                                _showToast('Tutor record removed.');
                                              } else if (result == 'saved') {
                                                setState(() {});
                                              }
                                            },
                                          ),
                                          IconButton(
                                            tooltip: 'Edit Tutor Account',
                                            visualDensity: VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 18,
                                              color: Color(0xFF4B5563),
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
                                                _showToast('Tutor account updated.');
                                              } else if (result == 'deleted') {
                                                setState(() {
                                                  _tutors.removeWhere(
                                                    (item) => item.tutorID == tutor.tutorID,
                                                  );
                                                });
                                                _showToast('Tutor record removed.');
                                              }
                                            },
                                          ),
                                          IconButton(
                                            tooltip: 'Delete Tutor',
                                            visualDensity: VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: Color(0xFF4B5563),
                                            ),
                                            onPressed: () => _openDeleteDialog(tutor),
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
                        onPressed: _openAddTutorDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'ADD NEW TUTOR',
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