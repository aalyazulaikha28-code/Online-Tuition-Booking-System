
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TutorRegistrationScreen extends StatefulWidget {
  final String icNumber;

  const TutorRegistrationScreen({super.key, required this.icNumber});

  @override
  State<TutorRegistrationScreen> createState() => _TutorRegistrationScreenState();
}

class _TutorRegistrationScreenState extends State<TutorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _universityController = TextEditingController();
  final _majorController = TextEditingController();
  final _experienceController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  String? _qualification;
  File? _icFront;
  File? _icBack;
  File? _transcript;

  final Color backgroundColor = const Color(0xFFDCECF8);
  final Color cardColor = const Color(0xFF4E7089);
  final Color buttonColor = const Color(0xFF5145E5);

  Future<void> _pickImage(String type) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      if (type == 'front') _icFront = File(image.path);
      if (type == 'back') _icBack = File(image.path);
      if (type == 'transcript') _transcript = File(image.path);
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _universityController.clear();
    _majorController.clear();
    _experienceController.clear();

    setState(() {
      _qualification = null;
      _icFront = null;
      _icBack = null;
      _transcript = null;
    });
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;

    if (_icFront == null || _icBack == null || _transcript == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload all required documents.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form completed! Backend connection is next.')),
    );
  }

  Widget _sectionTitle(IconData icon, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: Colors.white, size: 21),
          const SizedBox(width: 7),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ]),
        if (subtitle.isNotEmpty)
          Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _textField(TextEditingController controller, String hint, {bool readOnly = false, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      validator: validator,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _uploadButton(String label, File? file, VoidCallback onPressed) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
            child: Text(
              file == null ? label : file.path.split('/').last,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(width: 9),
        SizedBox(
          height: 40,
          child: ElevatedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.upload, size: 15),
            label: const Text('Upload', style: TextStyle(fontSize: 10)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD9D9D9),
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _universityController.dispose();
    _majorController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 25),
            child: Column(
              children: [
                const Text('Verification', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Complete your profile to verify your tutor profile', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                const SizedBox(height: 19),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(Icons.badge_outlined, 'Identification Verification', ''),
                      const SizedBox(height: 17),

                      _fieldLabel('National Registration ID Card (NRIC)'),
                      _textField(
                        TextEditingController(text: widget.icNumber),
                        'IC Number',
                        readOnly: true,
                      ),
                      const SizedBox(height: 12),

                      _fieldLabel('Upload Your ID (Front & Back)'),
                      _uploadButton('Front of IC', _icFront, () => _pickImage('front')),
                      const SizedBox(height: 7),
                      _uploadButton('Back of IC', _icBack, () => _pickImage('back')),
                      const Padding(
                        padding: EdgeInsets.only(top: 5, bottom: 15),
                        child: Text('JPG, JPEG, PNG, WEBP and PDF', style: TextStyle(color: Colors.white60, fontSize: 9)),
                      ),

                      _sectionTitle(Icons.school, 'Academic Qualifications', 'Add your highest education degree and certificates'),
                      const SizedBox(height: 17),

                      _fieldLabel('Highest Qualification Level'),
                      DropdownButtonFormField<String>(
                        initialValue: _qualification,
                        hint: const Text('Select your qualification level', style: TextStyle(fontSize: 11)),
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                        ),
                        items: ['SPM', 'STPM', 'Diploma', 'Bachelor Degree', 'Master Degree', 'PhD']
                            .map((value) => DropdownMenuItem(value: value, child: Text(value, style: const TextStyle(fontSize: 12))))
                            .toList(),
                        onChanged: (value) => setState(() => _qualification = value),
                        validator: (value) => value == null ? 'Please select your qualification.' : null,
                      ),
                      const SizedBox(height: 12),

                      _fieldLabel('University / Institution'),
                      _textField(_universityController, 'e.g. Universiti Sultan Zainal Abidin (UniSZA)', validator: (v) => v == null || v.trim().isEmpty ? 'Required field' : null),
                      const SizedBox(height: 12),

                      _fieldLabel('Field of Study / Major'),
                      _textField(_majorController, 'e.g. Computer Science', validator: (v) => v == null || v.trim().isEmpty ? 'Required field' : null),
                      const SizedBox(height: 12),

                      _fieldLabel('Years of Experience'),
                      _textField(_experienceController, 'Enter years of experience', validator: (v) => v == null || v.trim().isEmpty ? 'Required field' : null),
                      const SizedBox(height: 12),

                      _fieldLabel('Upload Academic Transcript'),
                      _uploadButton('Choose transcript', _transcript, () => _pickImage('transcript')),
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text('JPG, JPEG, PNG, WEBP and PDF', style: TextStyle(color: Colors.white60, fontSize: 9)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 17),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          onPressed: _resetForm,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9D9D9), foregroundColor: Colors.black54, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))),
                          child: const Text('RESET', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(backgroundColor: buttonColor, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))),
                          child: const Text('REGISTER', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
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
