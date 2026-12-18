import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String _generateAccountNumber() {
    final rnd = Random.secure();
    return List.generate(10, (_) => rnd.nextInt(10)).join();
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'network-request-failed':
        return 'Check your internet connection';
      default:
        return e.message ?? 'Registration failed';
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> register() async {
    if (isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    User? createdUser;

    try {
      final email = emailController.text.trim().toLowerCase();
      final name = nameController.text.trim();

      // 1. Firebase Authentication: create account
      final result =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: passwordController.text,
      );

      final newUser = result.user!;
      createdUser = newUser;

      await newUser.updateDisplayName(name);

      // 2. Create customer profile
      final customer = Customer(
        id: newUser.uid,
        fullName: name,
        email: email,
        accountNumber: _generateAccountNumber(),
        balance: 0,
        accountType: 'Savings',
      );

      // 3. Save both Firestore documents together
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      // Customer information
      batch.set(
        firestore.collection('customers').doc(newUser.uid),
        customer.toMap(),
      );

      // User account and role information
      batch.set(
        firestore.collection('users').doc(newUser.uid),
        {
          'uid': newUser.uid,
          'fullName': name,
          'email': email,
          'role': 'customer',
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();

      // 4. Sign out after registration
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      _showMessage('Account created successfully! Please login.');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(_authErrorMessage(e));
    } catch (e) {
      // Remove the newly created Auth account if profile creation failed
      try {
        await createdUser?.delete();
      } catch (_) {}

      if (!mounted) return;

      _showMessage('Registration failed. Check Firestore Rules and internet.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffix,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null) return 'Enter a valid email';

    final ok = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(value.trim());

    return ok ? null : 'Enter a valid email';
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Min 8 characters, with letters and numbers';
    }

    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'\d').hasMatch(value);

    return (hasLetter && hasDigit)
        ? null
        : 'Min 8 characters, with letters and numbers';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(
                Icons.person_add_alt_1,
                size: 70,
                color: Color(0xFF1565C0),
              ),
              const SizedBox(height: 20),
              const Text(
                'Create Your Account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              buildField(
                controller: nameController,
                label: 'Full Name',
                icon: Icons.person,
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter your name'
                        : null,
              ),

              buildField(
                controller: emailController,
                label: 'Email Address',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),

              buildField(
                controller: passwordController,
                label: 'Password',
                icon: Icons.lock,
                obscure: hidePassword,
                suffix: IconButton(
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
                validator: _validatePassword,
              ),

              buildField(
                controller: confirmPasswordController,
                label: 'Confirm Password',
                icon: Icons.lock_outline,
                obscure: hideConfirmPassword,
                suffix: IconButton(
                  icon: Icon(
                    hideConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      hideConfirmPassword = !hideConfirmPassword;
                    });
                  },
                ),
                validator: (value) =>
                    value != passwordController.text
                        ? 'Passwords do not match'
                        : null,
              ),

              const SizedBox(height: 5),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('CREATE ACCOUNT'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}