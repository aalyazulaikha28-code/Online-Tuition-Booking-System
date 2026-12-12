import 'package:flutter/material.dart';
import '../../models/tutor_model.dart';

class EditTutorScreen extends StatefulWidget {
  final Tutor tutor;

  const EditTutorScreen({super.key, required this.tutor});

  @override
  State<EditTutorScreen> createState() => _EditTutorScreenState();
}

class _EditTutorScreenState extends State<EditTutorScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _qualificationCtrl;
  late String _selectedStatus;

  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color slateCard = Color(0xFF465C71);
  static const Color inkDark = Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.tutor.tutorName);
    _emailCtrl = TextEditingController(text: widget.tutor.email);
    _phoneCtrl = TextEditingController(text: widget.tutor.phoneNo);
    _qualificationCtrl = TextEditingController(text: widget.tutor.qualification);
    _selectedStatus = widget.tutor.status == 'Pending' ? 'Pending' : 'Active';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _qualificationCtrl.dispose();
    super.dispose();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _saveChanges() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty || email.isEmpty) {
      _showToast('Full Name and Email cannot be empty.');
      return;
    }

    final parts = name.split(RegExp(r'\s+'));
    final initials = parts.length == 1
        ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase();

    widget.tutor
      ..tutorName = name
      ..email = email
      ..phoneNo = _phoneCtrl.text.trim().isEmpty ? '-' : _phoneCtrl.text.trim()
      ..qualification =
          _qualificationCtrl.text.trim().isEmpty ? '-' : _qualificationCtrl.text.trim()
      ..status = _selectedStatus
      ..initials = initials;

    Navigator.pop(context, 'saved');
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Tutor Account?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          "Are you sure you want to delete '${widget.tutor.tutorName}' (${widget.tutor.email})?",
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
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, 'deleted');
            },
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildWhiteInput(
    TextEditingController controller, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: inkDark,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tutor = widget.tutor;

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
                      'Edit Tutor Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: inkDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kad Gelap Borang Suntingan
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                    const Text(
                                      'Modifying tutor rates & verification status',
                                      style: TextStyle(
                                        color: Color(0xFFD6E0EA),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(color: Color(0x33FFFFFF), height: 1),
                          const SizedBox(height: 14),

                          _buildFieldLabel('Full Name'),
                          _buildWhiteInput(_nameCtrl),
                          const SizedBox(height: 12),

                          _buildFieldLabel('Email'),
                          _buildWhiteInput(
                            _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          _buildFieldLabel('Phone Number'),
                          _buildWhiteInput(
                            _phoneCtrl,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),

                          _buildFieldLabel('Qualification / Institution'),
                          _buildWhiteInput(_qualificationCtrl),
                          const SizedBox(height: 12),

                          _buildFieldLabel('Account Status'),
                          DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, color: inkDark),
                            style: const TextStyle(
                              color: inkDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Active',
                                child: Text('Active (Account allowed to teach)'),
                              ),
                              DropdownMenuItem(
                                value: 'Pending',
                                child: Text('Pending (Awaiting verification)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedStatus = val);
                            },
                          ),
                          const SizedBox(height: 16),

                          SizedBox(
                            height: 40,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0B192C),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () =>
                                  _showToast('Password reset link sent to ${tutor.email}.'),
                              icon: const Icon(Icons.lock_reset, size: 16),
                              label: const Text(
                                'RESET TUTOR PASSWORD',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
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
                        onPressed: _saveChanges,
                        child: const Text(
                          'SAVE CHANGES',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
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
                                'CANCEL',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF0000),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _confirmDelete,
                              child: const Text(
                                'DELETE ACCOUNT',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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