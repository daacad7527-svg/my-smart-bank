import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  Widget buildFAQ(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: const Icon(
          Icons.help_outline,
          color: Color(0xFF1565C0),
        ),
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: const TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),

      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.support_agent,
                  size: 55,
                  color: Colors.white,
                ),
                SizedBox(height: 12),
                Text(
                  'How can we help you?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Find answers to common banking questions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          buildFAQ(
            'How can I check my balance?',
            'Open the Home page of SmartBank. Your available account balance is displayed there.',
          ),

          buildFAQ(
            'How can I deposit money?',
            'Open the Home page and select Deposit. Enter the amount and follow the instructions.',
          ),

          buildFAQ(
            'How can I withdraw money?',
            'Select Withdraw from the Home page. Enter an amount and submit your request.',
          ),

          buildFAQ(
            'How can I transfer money?',
            'Select Transfer, enter the recipient account number and amount, then follow the instructions.',
          ),

          buildFAQ(
            'How can I change my password?',
            'Go to Profile, open Settings, and select Change Password.',
          ),

          const SizedBox(height: 20),

          const Text(
            'Contact Support',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Email Support'),
              subtitle: const Text(
                'Contact information will be added later',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Support contact will be connected later.',
                    ),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.phone_outlined,
                color: Color(0xFF1565C0),
              ),
              title: const Text('Call Support'),
              subtitle: const Text(
                'Support phone number will be added later',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Support phone will be connected later.',
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'SmartBank Help Center • Version 1.0.0',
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