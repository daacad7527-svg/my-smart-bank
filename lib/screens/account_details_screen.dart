import 'package:flutter/material.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  static const Color primaryBlue = Color(0xFF1565C0);

  Widget detailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(icon, color: primaryBlue),
        title: Text(
          title,
          style: const TextStyle(color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text('Account Details'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFFE3F2FD),
            child: Icon(
              Icons.account_balance,
              size: 40,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              'SmartBank Account',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 25),

          detailItem(
            icon: Icons.person,
            title: 'Customer Name',
            value: 'SmartBank Customer',
          ),

          detailItem(
            icon: Icons.numbers,
            title: 'Account Number',
            value: 'SB-2026001',
          ),

          detailItem(
            icon: Icons.email,
            title: 'Email Address',
            value: 'customer@smartbank.com',
          ),

          detailItem(
            icon: Icons.account_balance_wallet,
            title: 'Account Type',
            value: 'Savings Account',
          ),

          detailItem(
            icon: Icons.attach_money,
            title: 'Currency',
            value: 'USD - US Dollar',
          ),

          detailItem(
            icon: Icons.check_circle,
            title: 'Account Status',
            value: 'Active',
          ),
        ],
      ),
    );
  }
}