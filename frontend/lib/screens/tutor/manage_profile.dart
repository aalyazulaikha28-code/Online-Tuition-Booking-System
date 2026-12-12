
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service.dart';
import '../../widgets/profile_ui.dart';
import '../../screens/change_password.dart';
import 'tutor_update_profile.dart';

class TutorProfileScreen extends StatefulWidget {
  final int tutorID;
  final Map<String, dynamic> tutor;
  final VoidCallback onLogout;

  const TutorProfileScreen({
    super.key,
    required this.tutorID,
    required this.tutor,
    required this.onLogout,
  });

  @override
  State<TutorProfileScreen> createState() =>
      _TutorProfileScreenState();
}

class _TutorProfileScreenState extends State<TutorProfileScreen> {
  late Map<String, dynamic> _tutorData;

  File? _profileImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _tutorData = _normalizeTutorData(widget.tutor);
    _fetchTutorProfile();
  }

  // NORMALIZE TUTOR DATA
  Map<String, dynamic> _normalizeTutorData(Map data) {
    final tutor = Map<String, dynamic>.from(data);

    tutor['tutorID'] ??= tutor['tutor_id'] ?? tutor['id'];
    tutor['tutorName'] ??= tutor['name'] ?? '';
    tutor['phoneNo'] ??=
        tutor['phoneNumber'] ?? tutor['phone'] ?? '';

    return tutor;
  }

  // GET TUTOR PROFILE
  Future<void> _fetchTutorProfile() async {
    setState(() => _isLoading = true);

    try {
      final result = await ApiService.getTutorProfile(
        tutorID: widget.tutorID,
      );

      if (!mounted) return;

      dynamic profileData =
          result['tutor'] ?? result['data'] ?? result;

      if (profileData is Map &&
          profileData['tutor'] is Map) {
        profileData = profileData['tutor'];
      }

      if (profileData is Map) {
        setState(() {
          _tutorData = _normalizeTutorData(profileData);
          _tutorData['tutorID'] = widget.tutorID;
        });
      }
    } catch (e) {
      debugPrint('Error fetching tutor profile: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load tutor profile.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // PICK PROFILE IMAGE
  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint('Error selecting profile image: $e');
    }
  }

  // OPEN UPDATE PROFILE PAGE
  Future<void> _openUpdateProfilePage() async {
    final updatedTutor =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => TutorUpdateProfileScreen(
          tutor: {
            ..._tutorData,
            'tutorID': widget.tutorID,
            'tutorName': tutorName,
            'phoneNo': tutorPhone == '-' ? '' : tutorPhone,
          },
        ),
      ),
    );

    if (!mounted) return;

    if (updatedTutor != null) {
      setState(() {
        _tutorData = _normalizeTutorData(updatedTutor);
        _tutorData['tutorID'] = widget.tutorID;
      });
    }
  }

  // LOGOUT CONFIRMATION
  Future<void> _showLogoutConfirmation() async {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // LOGOUT ICON
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE0E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Color(0xFFD93636),
                    size: 27,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Are you sure you want to log out?',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 22),

                // YES, LOG OUT
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      widget.onLogout();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE74646),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'YES, LOG OUT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                // CANCEL
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9D9D9),
                      foregroundColor: Colors.black54,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // TUTOR DATA
  String get tutorName =>
      _tutorData['tutorName']?.toString().isNotEmpty == true
          ? _tutorData['tutorName'].toString()
          : 'TUTOR NAME';

  String get tutorEmail =>
      (_tutorData['email'] ?? _tutorData['tutorEmail'])
          ?.toString() ??
      'tutor@domain.com';

  String get tutorPhone {
    final phone = _tutorData['phoneNo']?.toString() ??
        _tutorData['phoneNumber']?.toString() ??
        _tutorData['phone']?.toString();

    return (phone == null || phone.isEmpty) ? '-' : phone;
  }

  String get tutorEducation =>
      _tutorData['education']?.toString().isNotEmpty == true
          ? _tutorData['education'].toString()
          : '-';

  String get tutorUniversity =>
      _tutorData['university']?.toString().isNotEmpty == true
          ? _tutorData['university'].toString()
          : '-';

  String get tutorMajor =>
      _tutorData['major']?.toString().isNotEmpty == true
          ? _tutorData['major'].toString()
          : '-';

  String get tutorExperience =>
      _tutorData['experience']?.toString().isNotEmpty == true
          ? _tutorData['experience'].toString()
          : '-';

  String? get avatarUrl =>
      _tutorData['profileImage']?.toString();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDCE9F7),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // PROFILE HEADER
            ProfileHeader(
              name: tutorName,
              email: tutorEmail,
              profileImage: _profileImage,
              avatarUrl: avatarUrl,
              onImageTap: _pickImage,
              backgroundImage: 'assets/images/sp.jpg',
            ),

            const SizedBox(height: 18),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: LinearProgressIndicator(),
              ),

            // PERSONAL INFORMATION
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoField('Full Name', tutorName),
                        _infoField('Email', tutorEmail),
                        _infoField('Phone Number', tutorPhone),
                        _infoField('Education', tutorEducation),
                        _infoField('University', tutorUniversity),
                        _infoField('Major', tutorMajor),
                        _infoField('Experience', tutorExperience),

                        const SizedBox(height: 6),

                        // UPDATE PROFILE
                        Center(
                          child: SizedBox(
                            width: 175,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : _openUpdateProfilePage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF4F6D82),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Update Profile',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // CHANGE PASSWORD
                  _actionButton(
                    Icons.edit_square,
                    'Change Password',
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ChangePasswordScreen(
                            userID: widget.tutorID,
                            userRole: 'tutor',
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  // LOG OUT
                  _actionButton(
                    Icons.logout,
                    'Log Out',
                    _showLogoutConfirmation,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // INFORMATION FIELD
  Widget _infoField(String label, String value) {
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
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 6),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFD2D8DD),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF7D9BB0),
              ),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ACTION BUTTON
  Widget _actionButton(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 21),
            const SizedBox(width: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
