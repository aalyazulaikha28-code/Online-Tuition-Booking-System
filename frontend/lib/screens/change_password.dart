
import 'package:flutter/material.dart';
import '../widgets/custom_ui.dart';
import '../services/api_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  final int userID;
  final String userRole;

  const ChangePasswordScreen({
    super.key,
    required this.userID,
    required this.userRole,
  });

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  int currentStep = 0;

  final TextEditingController currentPasswordController =
      TextEditingController();

  final TextEditingController newPasswordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool hideCurrentPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // CONTINUE TO SET NEW PASSWORD
  Future<void> continueToNewPassword() async {
    if (currentPasswordController.text.trim().isEmpty) {
      showMessage('Please enter your current password.');
      return;
    }

    try {
      await ApiService.verifyCurrentPassword(
        userID: widget.userID,
        userRole: widget.userRole,
        currentPassword: currentPasswordController.text,
      );

      if (!mounted) return;

      setState(() {
        currentStep = 1;
      });

    } catch (error) {
      showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // SUBMIT NEW PASSWORD
  Future<void> submitNewPassword() async {
  final newPassword = newPasswordController.text;
  final confirmPassword = confirmPasswordController.text;

  if (newPassword.isEmpty || confirmPassword.isEmpty) {
    showMessage('Please fill in all password fields.');
    return;
  }

  if (newPassword.length < 8) {
    showMessage('Password must be at least 8 characters.');
    return;
  }

  if (newPassword != confirmPassword) {
    showMessage('Passwords do not match.');
    return;
  }

  try {
    await ApiService.changePassword(
      userID: widget.userID,
      userRole: widget.userRole,
      currentPassword: currentPasswordController.text,
      newPassword: newPassword,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Password Changed!',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Your password has been changed successfully.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

  } catch (error) {
    showMessage(
      error.toString().replaceFirst('Exception: ', ''),
    );
  }
}

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // PASSWORD INPUT FIELD
  Widget passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isHidden,
    required VoidCallback toggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 42,
          child: TextField(
            controller: controller,
            obscureText: isHidden,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              suffixIcon: IconButton(
                onPressed: toggleVisibility,
                icon: Icon(
                  isHidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: Colors.grey,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(
                  color: AppColors.primaryPurple,
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // PURPLE BUTTON
  Widget purpleButton({
    required String title,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 190,
      height: 43,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // PAGE 1 ILLUSTRATION
  Widget currentPasswordIllustration() {
    return SizedBox(
      height: 170,
      child: Center(
        child: Image.asset(
          'assets/images/currentPass.png',
          height: 160,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // PAGE 2 ILLUSTRATION
  Widget newPasswordIllustration() {
    return SizedBox(
      height: 175,
      child: Center(
        child: Image.asset(
          'assets/images/newPass.png',
          height: 165,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // PAGE 1
  Widget buildCurrentPasswordPage() {
    return Column(
      children: [
        const SizedBox(height: 22),

        const Text(
          'Change Password',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        currentPasswordIllustration(),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              passwordField(
                label: 'Current Password',
                hint: 'Enter Your Current Password',
                controller: currentPasswordController,
                isHidden: hideCurrentPassword,
                toggleVisibility: () {
                  setState(() {
                    hideCurrentPassword = !hideCurrentPassword;
                  });
                },
              ),

              const SizedBox(height: 7),

              const Text(
                'Please enter your current password to verify your identity.',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: purpleButton(
                  title: 'CONTINUE',
                  onPressed: continueToNewPassword,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PAGE 2
  Widget buildNewPasswordPage() {
    return Column(
      children: [
        const SizedBox(height: 22),

        const Text(
          'Set New Password',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        newPasswordIllustration(),

        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.slateCard,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              passwordField(
                label: 'New Password',
                hint: 'Enter Your New Password',
                controller: newPasswordController,
                isHidden: hideNewPassword,
                toggleVisibility: () {
                  setState(() {
                    hideNewPassword = !hideNewPassword;
                  });
                },
              ),

              const SizedBox(height: 12),

              passwordField(
                label: 'Confirm New Password',
                hint: 'Confirm Your Password',
                controller: confirmPasswordController,
                isHidden: hideConfirmPassword,
                toggleVisibility: () {
                  setState(() {
                    hideConfirmPassword = !hideConfirmPassword;
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        purpleButton(
          title: 'SUBMIT',
          onPressed: submitNewPassword,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // BACK BUTTON
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 18,
                  top: 10,
                ),
                child: GestureDetector(
                  onTap: () {
                    if (currentStep == 1) {
                      setState(() {
                        currentStep = 0;
                      });
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB9C9D1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 17,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: currentStep == 0
                    ? buildCurrentPasswordPage()
                    : buildNewPasswordPage(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
