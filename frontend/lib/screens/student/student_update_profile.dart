
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';

class StudentUpdateProfileScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentUpdateProfileScreen({
    super.key,
    required this.student,
  });

  @override
  State<StudentUpdateProfileScreen> createState() =>
      _StudentUpdateProfileScreenState();
}

class _StudentUpdateProfileScreenState
    extends State<StudentUpdateProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _schoolController;

  String? _selectedForm;
  File? _profileImage;

  bool _isUpdating = false;

  final List<String> _forms = [
    'Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5',
  ];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.student['studentName']?.toString() ?? '',
    );
    _emailController = TextEditingController(
      text: widget.student['email']?.toString() ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.student['phoneNo']?.toString() ?? '',
    );
    _schoolController = TextEditingController(
      text: widget.student['schoolName']?.toString() ?? '',
    );
    final currentForm = widget.student['formLevel']?.toString();

    _selectedForm = _forms.contains(currentForm)
        ? currentForm
        : null;
  }

  // PICK PROFILE IMAGE
  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  // RETRIEVE STUDENT DATA
  void _reset() {
    setState(() {
      _nameController.text =
          widget.student['studentName']?.toString() ?? '';
      _emailController.text =
          widget.student['email']?.toString() ?? '';
      _phoneController.text =
          widget.student['phoneNo']?.toString() ?? '';
      _schoolController.text =
          widget.student['schoolName']?.toString() ?? '';

      final currentForm =
          widget.student['formLevel']?.toString();

      _selectedForm = _forms.contains(currentForm)
          ? currentForm
          : null;

      _profileImage = null;
    });
  }

  // UPDATE STUDENT PROFILE
  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _schoolController.text.trim().isEmpty ||
        _selectedForm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all profile fields.'),
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final result = await ApiService.updateStudentProfile(
        studentID: int.parse(
          widget.student['studentID'].toString(),
        ),
        studentName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNo: _phoneController.text.trim(),
        formLevel: _selectedForm!,
        schoolName: _schoolController.text.trim(),
      );

      if (!mounted) return;

      final updatedStudent =
          Map<String, dynamic>.from(result['student']);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updatedStudent);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              // BACK BUTTON
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFD0D8DC),
                    foregroundColor: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Update Profile',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              // PROFILE PICTURE
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 75,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 69,
                        backgroundColor: const Color(0xFFECCFD8),
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!)
                            : null,
                        child: _profileImage == null
                            ? const Icon(
                                Icons.person,
                                size: 75,
                                color: AppColors.primaryPurple,
                              )
                            : null,
                      ),
                    ),
                    const Positioned(
                      bottom: 5,
                      right: 5,
                      child: Icon(
                        Icons.edit,
                        size: 25,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // PROFILE FORM
              CustomCard(
                color: AppColors.slateCard,
                radius: 22,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field('Full Name', _nameController),

                    _field(
                      'Email',
                      _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: _field(
                            'Phone Number',
                            _phoneController,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _formDropdown(),
                        ),
                      ],
                    ),

                    _field('School Name', _schoolController),

                    const SizedBox(height: 4),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ACTION BUTTONS
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: SecondaryButton(
                      text: 'RESET',
                      onPressed: _isUpdating ? () {} : _reset,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 7,
                    child: PrimaryPurpleButton(
                      text: _isUpdating ? 'UPDATING...' : 'UPDATE',
                      onPressed: _isUpdating ? () {} : _updateProfile,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TEXT FIELD
  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppStyles.label.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            decoration: AppStyles.inputDecoration('').copyWith(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FORM DROPDOWN
  Widget _formDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current Form',
          style: AppStyles.label.copyWith(
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          initialValue: _selectedForm,
          isExpanded: true,
          decoration: AppStyles.inputDecoration('').copyWith(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
          ),
          items: _forms.map((form) {
            return DropdownMenuItem(
              value: form,
              child: Text(
                form,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: _isUpdating
              ? null
              : (value) {
                  setState(() {
                    _selectedForm = value;
                  });
                },
        ),
      ],
    );
  }
}
