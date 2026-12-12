
import 'package:flutter/material.dart';

import '../widgets/custom_ui.dart';
import '../services/api_service.dart';
import 'signup_screen.dart';
import 'tutor/tutor_registration_screen.dart';
import 'tutor/tutor_dashboard.dart';
import 'student/student_registration_screen.dart';
import 'student/student_dashboard.dart';
import 'admin/admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  
Future<void> _login() async {
  if (_emailController.text.trim().isEmpty ||
      _passwordController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter your email and password.'),
      ),
    );
    return;
  }

  setState(() => _isLoading = true);

  try {
    final result = await ApiService.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    final user = result['user'];
    final role = user['role'];

    // TUTOR LOGIN
    if (role == 'Tutor') {
      final icNumber = user['icNumber']?.toString() ?? '';
      final tutorID = int.parse(user['userID'].toString());
      final tutorName = user['fullName']?.toString() ?? 'Tutor';

      final verificationCompleted =
          user['verificationCompleted'] == true;

      if (!verificationCompleted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TutorRegistrationScreen(
              tutorID: tutorID,
              tutorName: tutorName,
              icNumber: icNumber,
            ),
          ),
        );
      
        } else {
          final navigator = Navigator.of(context);

          navigator.pushReplacement(
            MaterialPageRoute(
              builder: (_) => TutorDashboard(
                tutorID: tutorID,
                tutorName: tutorName,
                onLogout: () {
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ),
          );
        }

    // STUDENT LOGIN
    } else if (role == 'Student') {
      final studentID = int.parse(user['userID'].toString());

      final verificationCompleted =
          user['verificationCompleted'] == true;

      if (!verificationCompleted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StudentRegistrationScreen(
              studentID: studentID,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StudentDashboard(
              studentID: studentID,
            ),
          ),
        );
      }

    // ADMIN LOGIN
    } else if (role == 'Admin') {
      final adminID = int.parse(user['userID'].toString());
      final adminName = user['fullName']?.toString() ?? 'Admin';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AdminDashboard(
            adminID: adminID,
            adminName: adminName,
          ),
        ),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid user role.'),
        ),
      );
    }

  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            children: [
              const Text(
                'Login',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Image.asset(
                'assets/images/login_art.png',
                height: 180,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                label: '',
                hint: 'email@domain.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              CustomTextField(
                label: '',
                hint: 'password',
                controller: _passwordController,
                isPassword: true,
              ),

              TextButton(
                onPressed: null,
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Colors.black54),
                ),
              ),

              const SizedBox(height: 8),

              PrimaryPurpleButton(
                text: 'LOG IN',
                onPressed: _login,
                isLoading: _isLoading,
              ),

              const SizedBox(height: 20),

              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 16),

              _socialButton(
                'Continue with Google',
                Icons.g_mobiledata,
              ),

              const SizedBox(height: 10),

              _socialButton(
                'Continue with Apple',
                Icons.apple,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Need an account? ',
                    style: TextStyle(color: Colors.black54),
                  ),
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignUpScreen(),
                              ),
                            );
                          },
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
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

  Widget _socialButton(String text, IconData icon) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: null,
        icon: Icon(icon, size: 26),
        label: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
