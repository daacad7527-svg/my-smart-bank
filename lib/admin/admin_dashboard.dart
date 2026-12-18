import 'package:flutter/material.dart';

import '../models/user_role_model.dart';
import 'customers_screen.dart';
import 'user_management_screen.dart';
import 'account_management_screen.dart';
import 'transactions_screen.dart';
import 'reports_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_login_screen.dart';

const Color adminBlue = Color(0xFF1565C0);
const Color adminBackground = Color(0xFFF5F8FF);

class AdminDashboard extends StatefulWidget {
  final UserRole currentRole;

  const AdminDashboard({
    super.key,
    required this.currentRole,
  });

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  final List<String> menuItems = [
    'Overview',
    'Customers',
    'Users',
    'Accounts',
    'Transactions',
    'Reports',
    'Settings',
  ];

  final List<IconData> menuIcons = [
    Icons.dashboard_outlined,
    Icons.people_outline,
    Icons.manage_accounts_outlined,
    Icons.account_balance_outlined,
    Icons.swap_horiz,
    Icons.bar_chart,
    Icons.settings_outlined,
  ];

  // Qaybaha uu role kasta geli karo
  List<int> get allowedPages {
    switch (widget.currentRole) {
      case UserRole.superAdmin:
        return [0, 1, 2, 3, 4, 5, 6];

      case UserRole.admin:
        return [0, 1, 3, 4, 5];

      case UserRole.staff:
        return [1];

      case UserRole.customer:
        return [];
    }
  }

  String get roleName {
    switch (widget.currentRole) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Admin';
      case UserRole.staff:
        return 'Staff';
      case UserRole.customer:
        return 'Customer';
    }
  }

  @override
  void initState() {
    super.initState();

    if (allowedPages.isNotEmpty) {
      selectedIndex = allowedPages.first;
    }
  }

  Widget _statCard(
    String title,
    String value,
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
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activityTile(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE3F2FD),
          child: Icon(icon, color: adminBlue),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _overviewPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              _statCard(
                'Total Customers',
                '1,250',
                Icons.people,
                Colors.blue,
              ),
              _statCard(
                'Total Accounts',
                '1,480',
                Icons.account_balance,
                Colors.green,
              ),
              _statCard(
                'Total Deposits',
                '\$85,000',
                Icons.arrow_downward,
                Colors.teal,
              ),
              _statCard(
                'Withdrawals',
                '\$32,000',
                Icons.arrow_upward,
                Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 15),
          _activityTile(
            'New customer registered',
            'Customer registration demo',
            Icons.person_add,
          ),
          _activityTile(
            'Deposit completed',
            'Deposit transaction demo',
            Icons.arrow_downward,
          ),
          _activityTile(
            'Withdrawal completed',
            'Withdrawal transaction demo',
            Icons.arrow_upward,
          ),
        ],
      ),
    );
  }

  Widget _selectedPage() {
    switch (selectedIndex) {
      case 0:
        return _overviewPage();

      case 1:
        return const CustomersScreen();

      case 2:
        return UserManagementScreen(
          currentRole: widget.currentRole,
        );

      case 3:
        return const AccountManagementScreen();

      case 4:
        return const TransactionsScreen();

      case 5:
        return const ReportsScreen();

      case 6:
        return const AdminSettingsScreen();

      default:
        return _overviewPage();
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminLoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adminBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'SmartBank Admin',
          style: TextStyle(
            color: adminBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Center(
            child: Text(
              roleName,
              style: const TextStyle(
                color: adminBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),
          const Icon(
            Icons.notifications_none,
            color: adminBlue,
          ),
          const SizedBox(width: 20),
          const CircleAvatar(
            backgroundColor: adminBlue,
            child: Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          // SIDEBAR
          Container(
            width: 190,
            color: Colors.white,
            child: Column(
              children: [
                const SizedBox(height: 25),
                const Icon(
                  Icons.account_balance,
                  size: 45,
                  color: adminBlue,
                ),
                const SizedBox(height: 8),
                const Text(
                  'ADMIN PANEL',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: adminBlue,
                  ),
                ),
                const SizedBox(height: 25),

                Expanded(
                  child: ListView(
                    children: allowedPages.map((pageIndex) {
                      return ListTile(
                        selected: selectedIndex == pageIndex,
                        selectedColor: adminBlue,
                        selectedTileColor:
                            const Color(0xFFE3F2FD),
                        leading: Icon(menuIcons[pageIndex]),
                        title: Text(
                          menuItems[pageIndex],
                          style: const TextStyle(fontSize: 13),
                        ),
                        onTap: () {
                          setState(() {
                            selectedIndex = pageIndex;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),

                const Divider(),

                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: const Text('Logout'),
                  onTap: _logout,
                ),
              ],
            ),
          ),

          // MAIN CONTENT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menuItems[selectedIndex],
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome, $roleName',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Expanded(
                    child: _selectedPage(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}