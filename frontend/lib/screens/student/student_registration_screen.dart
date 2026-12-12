
import 'package:flutter/material.dart';
import '../../widgets/custom_ui.dart';
import '../../services/api_service.dart';
import 'student_dashboard.dart';

class StudentRegistrationScreen extends StatefulWidget {
  final int studentID;

  const StudentRegistrationScreen({super.key, required this.studentID});

  @override
  State<StudentRegistrationScreen> createState() => _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen> {
  final _schoolController = TextEditingController();
  String? _selectedForm;
  bool _isLoading = false;

  final _forms = ['Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5'];

  void _reset() {
    if (_isLoading) return;
    _schoolController.clear();
    setState(() => _selectedForm = null);
  }

  Future<void> _register() async {
    if (_selectedForm == null || _schoolController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiService.verifyStudent(
        studentID: widget.studentID,
        formLevel: _selectedForm!,
        schoolName: _schoolController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StudentDashboard(
            studentID: widget.studentID,
          ),
        ),
      );

      // Dashboard navigation will be connected later.
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _schoolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            children: [
              const Text('Verification', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Complete your profile to verify your student profile',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 20),
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.school, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text('Academic Verification', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Please enter your education level for verification',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    const SizedBox(height: 20),
                    CustomDropdown(
                      label: 'Current Form',
                      hint: 'Select your current form',
                      items: _forms,
                      value: _selectedForm,
                      onChanged: (value) {
                        if (!_isLoading) {
                          setState(() => _selectedForm = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text('School Name', style: AppStyles.label.copyWith(color: Colors.white)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _schoolController,
                      enabled: !_isLoading,
                      decoration: AppStyles.inputDecoration('e.g. Sekolah Menengah Kebangsaan Kenangau'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: SecondaryButton(text: 'RESET', onPressed: _isLoading ? () {} : _reset),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 6,
                    child: PrimaryPurpleButton(
                      text: 'REGISTER',
                      onPressed: _isLoading ? () {} : _register,
                      isLoading: _isLoading,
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
}
