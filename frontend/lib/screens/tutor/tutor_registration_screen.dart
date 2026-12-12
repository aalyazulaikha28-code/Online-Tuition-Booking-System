import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';
import 'tutor_dashboard.dart';

class TutorRegistrationScreen extends StatefulWidget {
  final int tutorID;
  final String tutorName;
  final String icNumber;

  const TutorRegistrationScreen({
    super.key,
    required this.tutorID,
    required this.tutorName,
    required this.icNumber,
  });

  @override
  State<TutorRegistrationScreen> createState() =>
      _TutorRegistrationScreenState();
}

class _TutorRegistrationScreenState
    extends State<TutorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _ic = TextEditingController();
  final _university = TextEditingController();
  final _major = TextEditingController();
  final _experience = TextEditingController();

  final _picker = ImagePicker();

  String? _qualification;

  File? _icFront;
  File? _icBack;
  File? _transcript;

  bool _isLoading = false;

  final _qualifications = [
    'SPM',
    'STPM',
    'Diploma',
    'Bachelor Degree',
    'Master Degree',
    'PhD',
  ];

  @override
  void initState() {
    super.initState();
    _ic.text = widget.icNumber;
  }

  // PICK IMAGE
  Future<void> _pickImage(String type) async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null || !mounted) return;

    setState(() {
      final file = File(image.path);

      if (type == 'front') {
        _icFront = file;
      } else if (type == 'back') {
        _icBack = file;
      } else if (type == 'transcript') {
        _transcript = file;
      }
    });
  }

  // GET FILE NAME
  String? _fileName(File? file) {
    return file == null
        ? null
        : file.path.split(RegExp(r'[/\\]')).last;
  }

  // RESET FORM
  void _reset() {
    _formKey.currentState?.reset();

    _university.clear();
    _major.clear();
    _experience.clear();

    setState(() {
      _qualification = null;
      _icFront = null;
      _icBack = null;
      _transcript = null;
    });
  }

  // REGISTER TUTOR
  Future<void> _register() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    if (_university.text.trim().isEmpty ||
        _major.text.trim().isEmpty ||
        _experience.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please complete all academic information.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ApiService.verifyTutor(
        tutorID: widget.tutorID,
        education: _qualification!,
        university: _university.text.trim(),
        major: _major.text.trim(),
        experience: _experience.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tutor registration completed successfully!',
          ),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TutorDashboard(
            tutorID: widget.tutorID,
            tutorName: widget.tutorName,
            onLogout: () {
              Navigator.pop(context);
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // UPLOAD FIELD
  Widget _upload(
    String label,
    File? file,
    String type,
  ) {
    return CustomUploadField(
      label: label,
      fileName: _fileName(file),
      onUpload: () => _pickImage(type),
    );
  }

  // REGISTRATION CARD
  Widget _card() {
    return CustomCard(
      color: const Color(0xFF4E7089),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomSectionTitle(
            icon: Icons.badge_outlined,
            title: 'Identification Verification',
          ),

          const SizedBox(height: 17),

          const CustomFieldLabel(
            'National Registration ID Card (NRIC)',
          ),

          CustomFormField(
            hint: 'IC Number',
            controller: _ic,
            readOnly: true,
          ),

          const SizedBox(height: 12),

          const CustomFieldLabel(
            'Upload Your ID (Front & Back)',
          ),

          _upload('Front of IC', _icFront, 'front'),

          const SizedBox(height: 7),

          _upload('Back of IC', _icBack, 'back'),

          const CustomUploadNote(),

          const CustomSectionTitle(
            icon: Icons.school,
            title: 'Academic Qualifications',
            subtitle:
                'Add your highest education degree and certificates',
          ),

          const SizedBox(height: 17),

          CustomDropdown(
            label: 'Highest Qualification Level',
            hint: 'Select your qualification level',
            items: _qualifications,
            value: _qualification,
            onChanged: (v) {
              setState(() {
                _qualification = v;
              });
            },
            validator: (v) {
              return v == null
                  ? 'Please select your qualification.'
                  : null;
            },
          ),

          const SizedBox(height: 12),

          const CustomFieldLabel('University / Institution'),

          CustomFormField(
            hint: 'e.g. Universiti Sultan Zainal Abidin (UniSZA)',
            controller: _university,
          ),

          const SizedBox(height: 12),

          const CustomFieldLabel('Field of Study / Major'),

          CustomFormField(
            hint: 'e.g. Computer Science',
            controller: _major,
          ),

          const SizedBox(height: 12),

          const CustomFieldLabel('Years of Experience'),

          CustomFormField(
            hint: 'Enter years of experience',
            controller: _experience,
          ),

          const SizedBox(height: 12),

          const CustomFieldLabel(
            'Upload Academic Transcript',
          ),

          _upload(
            'Choose transcript',
            _transcript,
            'transcript',
          ),

          const CustomUploadNote(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ic.dispose();
    _university.dispose();
    _major.dispose();
    _experience.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              24,
              30,
              24,
              25,
            ),
            child: Column(
              children: [
                const Text(
                  'Verification',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Complete your profile to verify your tutor profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),

                const SizedBox(height: 19),

                _card(),

                const SizedBox(height: 17),

                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        text: 'RESET',
                        onPressed: _isLoading ? null : _reset,
                        textColor: Colors.black54,
                      ),
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      flex: 2,
                      child: PrimaryPurpleButton(
                        text: _isLoading
                            ? 'REGISTERING...'
                            : 'REGISTER',
                        onPressed: _isLoading ? null : _register,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}