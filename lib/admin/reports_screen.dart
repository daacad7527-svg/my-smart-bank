import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const Color primaryBlue = Color(0xFF1565C0);

  final List<Map<String, dynamic>> monthlyData = const [
    {'month': 'Jan', 'amount': 4500.0},
    {'month': 'Feb', 'amount': 6200.0},
    {'month': 'Mar', 'amount': 3800.0},
    {'month': 'Apr', 'amount': 7500.0},
    {'month': 'May', 'amount': 5800.0},
    {'month': 'Jun', 'amount': 9000.0},
  ];

  Widget reportCard(
    String title,
    String amount,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      width: 210,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget monthlyChart() {
    final double maxAmount = monthlyData
        .map((item) => item['amount'] as double)
        .reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Deposits Report',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: monthlyData.map((item) {
                  final double amount = item['amount'];
                  final double barHeight =
                      (amount / maxAmount) * 135;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '\$${(amount / 1000).toStringAsFixed(1)}k',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 25,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: primaryBlue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['month'],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget reportItem(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE3F2FD),
          child: Icon(icon, color: primaryBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              reportCard(
                'Total Deposits',
                '\$85,000',
                Icons.arrow_downward,
                Colors.green,
              ),
              reportCard(
                'Total Withdrawals',
                '\$32,000',
                Icons.arrow_upward,
                Colors.orange,
              ),
              reportCard(
                'Total Transfers',
                '\$18,500',
                Icons.swap_horiz,
                Colors.blue,
              ),
              reportCard(
                'Total Transactions',
                '1,250',
                Icons.receipt_long,
                Colors.purple,
              ),
            ],
          ),

          const SizedBox(height: 25),

          monthlyChart(),

          const SizedBox(height: 25),

          const Text(
            'Available Reports',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          reportItem(
            'Deposit Report',
            'Summary of customer deposits',
            Icons.download,
          ),

          reportItem(
            'Withdrawal Report',
            'Summary of customer withdrawals',
            Icons.upload,
          ),

          reportItem(
            'Transfer Report',
            'Summary of money transfers',
            Icons.swap_horiz,
          ),

          reportItem(
            'Account Report',
            'Overview of bank accounts',
            Icons.account_balance,
          ),
        ],
      ),
    );
  }
}