import 'package:flutter/material.dart';
import 'admin/admin_module.dart';

void main() {
  runApp(const AdminTestApp());
}

class AdminTestApp extends StatelessWidget {
  const AdminTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Module',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const AdminModule(),
    );
  }
}
