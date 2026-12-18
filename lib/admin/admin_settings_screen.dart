import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState
    extends State<AdminSettingsScreen> {
  static const Color primaryBlue = Color(0xFF1565C0);

  final TextEditingController bankNameController =
      TextEditingController(text: 'SmartBank');

  final TextEditingController emailController =
      TextEditingController(text: 'admin@smartbank.com');

  final TextEditingController phoneController =
      TextEditingController(text: '+252 90 0000000');

  bool emailNotifications = true;
  bool transactionNotifications = true;
  bool securityAlerts = true;
  bool maintenanceMode = false;

  void saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully! (Demo)'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: primaryBlue,
        ),
      ),
    );
  }

  Widget settingsCard({required Widget child}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget notificationSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      value: value,
      activeColor: primaryBlue,
      onChanged: onChanged,
    );
  }

  @override
  void dispose() {
    bankNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manage your SmartBank system settings.',
            style: TextStyle(color: Colors.grey),
          ),

          sectionTitle('Bank Information'),

          settingsCard(
            child: Column(
              children: [
                TextField(
                  controller: bankNameController,
                  decoration: const InputDecoration(
                    labelText: 'Bank Name',
                    prefixIcon: Icon(Icons.account_balance),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Bank Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Bank Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),

          sectionTitle('Notification Settings'),

          settingsCard(
            child: Column(
              children: [
                notificationSwitch(
                  'Email Notifications',
                  'Receive email notifications.',
                  emailNotifications,
                  (value) {
                    setState(() {
                      emailNotifications = value;
                    });
                  },
                ),
                const Divider(),
                notificationSwitch(
                  'Transaction Notifications',
                  'Get alerts about transactions.',
                  transactionNotifications,
                  (value) {
                    setState(() {
                      transactionNotifications = value;
                    });
                  },
                ),
                const Divider(),
                notificationSwitch(
                  'Security Alerts',
                  'Receive important security alerts.',
                  securityAlerts,
                  (value) {
                    setState(() {
                      securityAlerts = value;
                    });
                  },
                ),
              ],
            ),
          ),

          sectionTitle('System Settings'),

          settingsCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Maintenance Mode',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Demo option for system maintenance.',
                  ),
                  value: maintenanceMode,
                  activeColor: primaryBlue,
                  onChanged: (value) {
                    setState(() {
                      maintenanceMode = value;
                    });
                  },
                ),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.info_outline,
                    color: primaryBlue,
                  ),
                  title: Text('System Version'),
                  subtitle: Text('SmartBank v1.0.0'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: saveSettings,
              icon: const Icon(Icons.save),
              label: const Text(
                'SAVE SETTINGS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}