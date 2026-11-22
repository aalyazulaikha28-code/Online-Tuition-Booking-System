import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../lib/widgets/widgets/custom_ui.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _selectedRole;
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match!')),
      );
      return;
    }
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a role (Student or Tutor)')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;

    try {
      // 1. Register Auth User
      final res = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = res.user;
      if (user != null) {
        // 2. Insert into 'users' table
        await supabase.from('users').insert({
          'user_id': user.id,
          'full_name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone_number': _phoneController.text.trim(),
          'role': _selectedRole,
        });

        // 3. Create empty role profile row automatically
        if (_selectedRole == 'Student') {
          await supabase.from('student_profiles').insert({'student_id': user.id});
        } else {
          await supabase.from('tutor_profiles').insert({'tutor_id': user.id});
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created! Please log in.')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text('Sign Up', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
              CustomTextField(label: 'Full Name', hint: 'Enter your name', controller: _nameController),
              CustomTextField(label: 'Email', hint: 'email@domain.com', controller: _emailController, keyboardType: TextInputType.emailAddress),
              CustomTextField(label: 'Phone Number', hint: '012-3456789', controller: _phoneController, keyboardType: TextInputType.phone),
              CustomTextField(label: 'Password', hint: 'Enter a password', controller: _passwordController, isPassword: true),
              CustomTextField(label: 'Confirm Password', hint: 'Confirm the password', controller: _confirmPasswordController, isPassword: true),
              
              // Register As Dropdown
              const Text('Register as', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRole,
                    isExpanded: true,
                    hint: const Text('choose your role', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    items: ['Student', 'Tutor']
                        .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedRole = val),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryPurpleButton(text: 'SIGN UP', onPressed: _signUp, isLoading: _isLoading),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? ', style: TextStyle(color: Colors.black54)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text('Log In', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: Colors.grey))),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleSocialIcon(Icons.g_mobiledata),
                  const SizedBox(width: 20),
                  _circleSocialIcon(Icons.apple),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleSocialIcon(IconData icon) {
    return InkWell(
      onTap: () {},
      child: CircleAvatar(
        radius: 26,
        backgroundColor: Colors.white,
        child: Icon(icon, size: 30, color: Colors.black87),
      ),
    );
  }
}