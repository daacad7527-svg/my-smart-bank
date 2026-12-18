import 'package:flutter/material.dart';
import 'admin/admin_login_screen.dart';

void main() {
  runApp(const SmartBankAdminApp());
}

class SmartBankAdminApp extends StatelessWidget {
  const SmartBankAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartBank Admin Portal',
      theme: ThemeData(
        primaryColor: const Color(0xFF1565C0),
        scaffoldBackgroundColor: const Color(0xFFF5F8FF),
        useMaterial3: true,
      ),
      home: const AdminLoginScreen(),
    );
  }
}