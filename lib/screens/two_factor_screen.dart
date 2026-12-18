import 'package:flutter/material.dart';

const Color securityBlue = Color(0xFF1565C0);
const Color securityBackground = Color(0xFFF5F8FF);

class TwoFactorScreen extends StatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  State<TwoFactorScreen> createState() =>
      _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  bool isEnabled = false;
  String verificationMethod = 'Email';

  void saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnabled
              ? 'Demo: 2FA enabled using $verificationMethod'
              : 'Demo: 2FA disabled',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: securityBackground,
      appBar: AppBar(
        title: const Text('Two-Factor Authentication'),
        backgroundColor: securityBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user,
                  size: 55,
                  color: securityBlue,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Protect Your Account',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Two-Factor Authentication adds an extra '
              'layer of security to your SmartBank account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 30),

            // SECURITY STATUS

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    isEnabled
                        ? Icons.verified_user
                        : Icons.shield_outlined,
                    color: isEnabled
                        ? Colors.green
                        : Colors.orange,
                    size: 35,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Security Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          isEnabled
                              ? '2FA is enabled'
                              : '2FA is disabled',
                          style: TextStyle(
                            color: isEnabled
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ENABLE 2FA

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: SwitchListTile(
                value: isEnabled,
                activeThumbColor: securityBlue,
                title: const Text(
                  'Enable 2FA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Turn on additional account protection',
                ),
                onChanged: (value) {
                  setState(() {
                    isEnabled = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Verification Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // EMAIL OPTION

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: RadioListTile<String>(
                value: 'Email',
                groupValue: verificationMethod,
                activeColor: securityBlue,
                secondary: const Icon(
                  Icons.email_outlined,
                  color: securityBlue,
                ),
                title: const Text('Email Verification'),
                subtitle: const Text(
                  'Receive a verification code by email',
                ),
                onChanged: (value) {
                  setState(() {
                    verificationMethod = value!;
                  });
                },
              ),
            ),

            const SizedBox(height: 12),

            // SMS OPTION

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: RadioListTile<String>(
                value: 'SMS',
                groupValue: verificationMethod,
                activeColor: securityBlue,
                secondary: const Icon(
                  Icons.sms_outlined,
                  color: securityBlue,
                ),
                title: const Text('SMS Verification'),
                subtitle: const Text(
                  'Receive a verification code by SMS',
                ),
                onChanged: (value) {
                  setState(() {
                    verificationMethod = value!;
                  });
                },
              ),
            ),

            const SizedBox(height: 25),

            // SAVE BUTTON

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: securityBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Security Settings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Note: This is a demonstration. Real SMS and '
              'email verification require a secure backend '
              'and verification service.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}