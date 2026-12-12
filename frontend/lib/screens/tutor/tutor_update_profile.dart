import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import '../../services/api_service.dart';

class TutorUpdateProfileScreen extends StatefulWidget {
  final Map<String, dynamic> tutor;

  const TutorUpdateProfileScreen({
    super.key,
    required this.tutor,
  });

  @override
  State<TutorUpdateProfileScreen> createState() =>
      _TutorUpdateProfileScreenState();
}

class _TutorUpdateProfileScreenState
    extends State<TutorUpdateProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _universityController;
  late final TextEditingController _majorController;
  late final TextEditingController _experienceController;

  final List<String> _qualificationOptions = [
    'Certificate',
    'Diploma',
    "Bachelor's Degree",
    "Master's Degree",
    'Doctor of Philosophy (PhD)',
    'Other',
  ];

  String? _selectedEducation;

  XFile? _profileImage;
  PlatformFile? _transcriptFile;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.tutor['tutorName']?.toString() ?? '',
    );

    _emailController = TextEditingController(
      text: widget.tutor['email']?.toString() ?? '',
    );

    _phoneController = TextEditingController(
      text: widget.tutor['phoneNo']?.toString() ?? '',
    );

    _universityController = TextEditingController(
      text: widget.tutor['university']?.toString() ?? '',
    );

    _majorController = TextEditingController(
      text: widget.tutor['major']?.toString() ?? '',
    );

    _experienceController = TextEditingController(
      text: widget.tutor['experience']?.toString() ?? '',
    );

    
      final currentEducation =
          widget.tutor['education']?.toString().trim() ?? '';

      if (currentEducation.isNotEmpty) {
        final matchedQualification = _qualificationOptions.where(
          (qualification) =>
              qualification.toLowerCase() ==
              currentEducation.toLowerCase(),
        );

        if (matchedQualification.isNotEmpty) {
          _selectedEducation = matchedQualification.first;
        } else {
          _qualificationOptions.insert(0, currentEducation);
          _selectedEducation = currentEducation;
        }
      }

  }

  Future<void> _pickProfileImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() {
        _profileImage = image;
      });
    }
  }

  Future<void> _pickTranscript() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'webp',
        'pdf',
      ],
    );

    if (files.isNotEmpty && mounted) {
      setState(() {
        _transcriptFile = files.first;
      });
    }
  }


void _reset() {
  setState(() {
    _nameController.text =
        widget.tutor['tutorName']?.toString() ?? '';

    _emailController.text =
        widget.tutor['email']?.toString() ?? '';

    _phoneController.text =
        widget.tutor['phoneNo']?.toString() ?? '';

    _universityController.text =
        widget.tutor['university']?.toString() ?? '';

    _majorController.text =
        widget.tutor['major']?.toString() ?? '';

    _experienceController.text =
        widget.tutor['experience']?.toString() ?? '';

    final currentEducation =
        widget.tutor['education']?.toString().trim() ?? '';

    if (currentEducation.isNotEmpty) {
      final matchedQualification = _qualificationOptions.where(
        (qualification) =>
            qualification.toLowerCase() ==
            currentEducation.toLowerCase(),
      );

      if (matchedQualification.isNotEmpty) {
        _selectedEducation = matchedQualification.first;
      } else {
        if (!_qualificationOptions.contains(currentEducation)) {
          _qualificationOptions.insert(0, currentEducation);
        }

        _selectedEducation = currentEducation;
      }
    } else {
      _selectedEducation = null;
    }

    _profileImage = null;
    _transcriptFile = null;
  });
}


  Future<void> _updateProfile() async {
    final tutorName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phoneNo = _phoneController.text.trim();
    final university = _universityController.text.trim();
    final major = _majorController.text.trim();
    final experience = _experienceController.text.trim();

    if (tutorName.isEmpty ||
        email.isEmpty ||
        phoneNo.isEmpty ||
        _selectedEducation == null ||
        university.isEmpty ||
        major.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields.'),
        ),
      );
      return;
    }

    final tutorID = int.tryParse(
      widget.tutor['tutorID']?.toString() ?? '',
    );

    if (tutorID == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid Tutor ID.'),
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final result = await ApiService.updateTutorProfile(
        tutorID: tutorID,
        tutorName: tutorName,
        email: email,
        phoneNo: phoneNo,
        education: _selectedEducation!,
        university: university,
        major: major,
        experience: experience,
        profileImagePath: _profileImage?.path,
        transcriptPath: _transcriptFile?.path,
      );

      if (!mounted) return;

      final updatedTutor = result['tutor'] is Map
          ? Map<String, dynamic>.from(result['tutor'])
          : {
              ...widget.tutor,
              'tutorName': tutorName,
              'email': email,
              'phoneNo': phoneNo,
              'education': _selectedEducation,
              'university': university,
              'major': major,
              'experience': experience,
            };

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tutor profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updatedTutor);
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
    _universityController.dispose();
    _majorController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existingAvatar =
        widget.tutor['profileImage']?.toString();

    ImageProvider? avatarProvider;

    if (_profileImage != null) {
      avatarProvider = FileImage(File(_profileImage!.path));
    } else if (existingAvatar != null &&
        existingAvatar.isNotEmpty) {
      final imageUrl = existingAvatar.startsWith('http')
          ? existingAvatar
          : '${Uri.parse(ApiService.baseUrl).origin}$existingAvatar';

      avatarProvider = NetworkImage(imageUrl);
    }

    final existingTranscript =
        widget.tutor['transcriptPath']?.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFDCE8F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFBFC6CE),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: Color(0xFF5A626A),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Update Profile',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 22),

              // PROFILE IMAGE
              GestureDetector(
                onTap: _pickProfileImage,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 76,
                      backgroundColor: const Color(0xFFE8B7A6),
                      backgroundImage: avatarProvider,
                      child: avatarProvider == null
                          ? const Icon(
                              Icons.person,
                              size: 72,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const Positioned(
                      bottom: 4,
                      right: 2,
                      child: Icon(
                        Icons.edit_square,
                        size: 26,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // PROFILE FORM
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF527084),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field('Full Name', _nameController),

                    _field(
                      'Email',
                      _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    _field(
                      'Phone Number',
                      _phoneController,
                      keyboardType: TextInputType.phone,
                    ),

                    _dropdownField(),

                    _field(
                      'University / Institution',
                      _universityController,
                      hint: 'e.g. Universiti Sultan Zainal Abidin (UniSZA)',
                    ),

                    _field(
                      'Field of Study / Major',
                      _majorController,
                      hint: 'e.g. Computer Science',
                    ),

                    _field(
                      'Years of Experience (Optional)',
                      _experienceController,
                      keyboardType: TextInputType.number,
                      hint: 'Enter your years of experience',
                    ),

                    _transcriptUpload(existingTranscript),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // RESET AND REGISTER BUTTONS
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _isUpdating ? null : _reset,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD5D3CE),
                          foregroundColor: const Color(0xFF6B6A67),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'RESET',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    flex: 7,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed:
                            _isUpdating ? null : _updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4725E8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _isUpdating ? 'UPDATING...' : 'REGISTER',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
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
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
            decoration: _inputDecoration(hint: hint),
          ),
        ],
      ),
    );
  }

  Widget _dropdownField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Highest Qualification Level',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selectedEducation,
            isExpanded: true,
            decoration: _inputDecoration(
              hint: 'Select your qualification level',
            ),
            items: _qualificationOptions.map((qualification) {
              return DropdownMenuItem<String>(
                value: qualification,
                child: Text(
                  qualification,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedEducation = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _transcriptUpload(String? existingTranscript) {
    final fileName = _transcriptFile?.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Academic Transcript',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 6),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF8AA3B5),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.description_outlined,
                color: Color(0xFF527084),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  fileName ??
                      (existingTranscript != null &&
                              existingTranscript.isNotEmpty
                          ? 'Existing transcript uploaded'
                          : 'No file selected'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              ElevatedButton(
                onPressed: _isUpdating ? null : _pickTranscript,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4725E8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Upload'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Supported formats: JPG, JPEG, PNG, WEBP and PDF',
          style: TextStyle(
            fontSize: 11,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFF8AA3B5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFF8AA3B5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFF4725E8),
          width: 1.5,
        ),
      ),
    );
  }
}
