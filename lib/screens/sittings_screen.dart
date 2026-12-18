import 'package:flutter/material.dart';

import 'change_password_screen.dart';
import 'help_support_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool darkMode = false;
  String language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),

      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // GENERAL SETTINGS

          const Text(
            'General Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.notifications,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Notifications'),
              subtitle: const Text(
                'Receive account notifications',
              ),
              value: notifications,
              onChanged: (value) {
                setState(() {
                  notifications = value;
                });
              },
            ),
          ),

          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.dark_mode,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Dark Mode'),
              subtitle: const Text(
                'Change application appearance',
              ),
              value: darkMode,
              onChanged: (value) {
                setState(() {
                  darkMode = value;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Demo setting updated',
                    ),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.language,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Language'),
              subtitle: Text(language),
              trailing: DropdownButton<String>(
                value: language,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(
                    value: 'English',
                    child: Text('English'),
                  ),
                  DropdownMenuItem(
                    value: 'Somali',
                    child: Text('Somali'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      language = value;
                    });
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 25),

          // SECURITY

          const Text(
            'Security',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.lock,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Change Password'),
              subtitle: const Text(
                'Update your account password',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const ChangePasswordScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          // SUPPORT

          const Text(
            'Support',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.support_agent,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Help & Support'),
              subtitle: const Text(
                'Get help with your SmartBank account',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const HelpSupportScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          // ABOUT

          const Text(
            'About',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Card(
            child: ListTile(
              leading: Icon(
                Icons.account_balance,
                color: Color(0xFF1565C0),
              ),
              title: Text('SmartBank'),
              subtitle: Text(
                'Banking Management System',
              ),
              trailing: Text('v1.0.0'),
            ),
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'SmartBank © 2026',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),

        ],
      ),
    );
  }
}