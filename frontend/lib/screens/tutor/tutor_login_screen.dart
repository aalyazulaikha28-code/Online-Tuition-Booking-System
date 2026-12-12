import 'package:flutter/material.dart';

class TutorLoginScreen extends StatelessWidget {
  const TutorLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor Login'),
      ),
      body: const Center(
        child: Text(
          'Ini adalah skrin Login Tutor.',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}