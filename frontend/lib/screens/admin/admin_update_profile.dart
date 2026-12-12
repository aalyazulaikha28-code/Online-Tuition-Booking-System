import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';

class AdminUpdateProfileScreen extends StatefulWidget {
  final Map<String, dynamic> admin;

  const AdminUpdateProfileScreen({
    super.key,
    required this.admin,
  });

  @override
  State<AdminUpdateProfileScreen> createState() =>
      _AdminUpdateProfileScreenState();
}

class _AdminUpdateProfileScreenState extends State<AdminUpdateProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  File? _profileImage;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.admin['adminName']?.toString() ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.admin['phoneNo']?.toString() ?? '',
    );
  }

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

  void _reset() {
    setState(() {
      _nameController.text = widget.admin['adminName']?.toString() ?? '';
      _phoneController.text = widget.admin['phoneNo']?.toString() ?? '';
      _profileImage = null;
    });
  }

  Future<void> _updateProfile() async {
    final fullName = _nameController.text.trim();
    final phoneNo = _phoneController.text.trim();

    if (fullName.isEmpty || phoneNo.isEmpty) {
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
      final adminIdRaw = widget.admin['adminID'] ??
          widget.admin['admin_id'] ??
          widget.admin['id'];

      if (adminIdRaw == null || adminIdRaw.toString().trim().isEmpty) {
        throw Exception('Admin ID is missing.');
      }

      final adminID = int.tryParse(adminIdRaw.toString().trim());
      if (adminID == null) {
        throw Exception('Invalid Admin ID.');
      }

      final result = await ApiService.updateAdminProfile(
        adminID: adminID,
        adminName: fullName,
        phoneNo: phoneNo,
      );

      if (!mounted) return;

      final updatedAdmin = result['admin'] is Map
          ? Map<String, dynamic>.from(result['admin'] as Map)
          : {
              ...widget.admin,
              'adminName': fullName,
              'phoneNo': phoneNo,
            };

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updatedAdmin);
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
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existingAvatar = widget.admin['profileImage']?.toString();

    ImageProvider? avatarProvider;
    if (_profileImage != null) {
      avatarProvider = FileImage(_profileImage!);
    } else if (existingAvatar != null && existingAvatar.isNotEmpty) {
      avatarProvider = NetworkImage(existingAvatar);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFDCE8F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            children: [
              // BACK BUTTON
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

              // PROFILE AVATAR + EDIT ICON
              GestureDetector(
                onTap: _pickImage,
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

              // PROFILE FORM CARD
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
                      'Phone Number',
                      _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // RESET & UPDATE BUTTONS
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
                            letterSpacing: 0.5,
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
                        onPressed: _isUpdating ? null : _updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4725E8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _isUpdating ? 'UPDATING...' : 'UPDATE',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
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
            decoration: InputDecoration(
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
            ),
          ),
        ],
      ),
    );
  }
}