import '../login_screen.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../widgets/profile_ui.dart';
import 'admin_update_profile.dart';

class AdminProfileScreen extends StatefulWidget {
  final int adminID;
  final Map<String, dynamic> admin;

  const AdminProfileScreen({
    super.key,
    required this.adminID,
    required this.admin,
  });

  @override
  State<AdminProfileScreen> createState() =>
      _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  late Map<String, dynamic> _adminData;

  File? _profileImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _adminData = _normalizeAdminData(widget.admin);
    _fetchAdminProfile();
  }

  // NORMALIZE ADMIN DATA
  Map<String, dynamic> _normalizeAdminData(Map data) {
    final admin = Map<String, dynamic>.from(data);

    admin['adminID'] ??= admin['admin_id'] ?? admin['id'];

    admin['adminName'] ??= admin['name'] ?? '';

    admin['phoneNo'] ??=
        admin['phoneNumber'] ?? admin['phone'] ?? '';

    return admin;
  }

  // GET ADMIN PROFILE
  Future<void> _fetchAdminProfile() async {
    setState(() => _isLoading = true);

    try {
      final result = await ApiService.getAdminProfile(
        adminID: widget.adminID,
      );

      if (!mounted) return;

      dynamic profileData =
          result['admin'] ?? result['data'] ?? result;

      if (profileData is Map && profileData['admin'] is Map) {
        profileData = profileData['admin'];
      }

      if (profileData is Map) {
        setState(() {
          _adminData = _normalizeAdminData(profileData);
          _adminData['adminID'] = widget.adminID;
        });
      }
    } catch (e) {
      debugPrint('Error fetching admin profile: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load admin profile.'),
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
    final updatedAdmin = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminUpdateProfileScreen(
          admin: {
            ..._adminData,
            'adminID': widget.adminID,
            'adminName': adminName,
            'phoneNo': adminPhone == '-' ? '' : adminPhone,
          },
        ),
      ),
    );

    if (!mounted) return;

    if (updatedAdmin != null) {
      setState(() {
        _adminData = _normalizeAdminData(updatedAdmin);
        _adminData['adminID'] = widget.adminID;
      });
    }
  }

  // CHANGE PASSWORD DIALOG
  Future<void> _showChangePasswordDialog() async {
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final currentPassword =
                    currentPassController.text;

                final newPassword =
                    newPassController.text;

                if (currentPassword.isEmpty ||
                    newPassword.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all fields.'),
                    ),
                  );
                  return;
                }

                if (newPassword.length < 8) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'New password must be at least 8 characters.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);

                _changePassword(
                  currentPassword,
                  newPassword,
                );
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    currentPassController.dispose();
    newPassController.dispose();
  }

  // CHANGE ADMIN PASSWORD
  Future<void> _changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    setState(() => _isLoading = true);

    try {
      final result = await ApiService.changeAdminPassword(
        adminID: widget.adminID,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;

      if (result['success'] == false ||
          result['status'] == 'error') {
        throw Exception(
          result['message'] ?? 'Unable to change password.',
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ??
                'Password changed successfully.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error changing admin password: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to change password: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // LOG OUT
  void _logout() {
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // ADMIN DATA
  String get adminName =>
      _adminData['adminName']?.toString() ?? 'ADMIN NAME';

  String get adminEmail =>
      (_adminData['email'] ?? _adminData['adminEmail'])
          ?.toString() ??
      'admin@domain.com';

  String get adminPhone {
  final phone = _adminData['phoneNo']?.toString() ??
      _adminData['phoneNumber']?.toString() ??
      _adminData['phone']?.toString();

  return (phone == null || phone.isEmpty) ? '-' : phone;
}

  String? get avatarUrl =>
      _adminData['profileImage']?.toString();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDCE9F7),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // PROFILE HEADER
            ProfileHeader(
              name: adminName,
              email: adminEmail,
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
                        _infoField('Full Name', adminName),

                        _infoField('Phone Number', adminPhone),

                        const SizedBox(height: 6),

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

                  const SizedBox(height: 14),

                  ProfileActionTile(
                    icon: Icons.edit_square,
                    title: 'Change Password',
                    onTap: _showChangePasswordDialog,
                  ),

                  const SizedBox(height: 12),

                  ProfileActionTile(
                    icon: Icons.logout,
                    title: 'Log Out',
                    onTap: _logout,
                  ),

                  const SizedBox(height: 24),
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
}
