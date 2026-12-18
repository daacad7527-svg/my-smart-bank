import 'package:flutter/material.dart';

class AccountManagementScreen extends StatefulWidget {
  const AccountManagementScreen({super.key});

  @override
  State<AccountManagementScreen> createState() =>
      _AccountManagementScreenState();
}

class _AccountManagementScreenState
    extends State<AccountManagementScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String searchText = '';

  final List<Map<String, dynamic>> accounts = [
    {
      'name': 'Ahmed Mohamed',
      'number': 'SB-1001',
      'type': 'Savings',
      'balance': 2500.0,
      'status': 'Active',
    },
    {
      'name': 'Fatima Ali',
      'number': 'SB-1002',
      'type': 'Current',
      'balance': 4200.0,
      'status': 'Active',
    },
    {
      'name': 'Abdi Hassan',
      'number': 'SB-1003',
      'type': 'Savings',
      'balance': 1800.0,
      'status': 'Blocked',
    },
  ];

  List<Map<String, dynamic>> get filteredAccounts {
    return accounts.where((account) {
      return account['name']
              .toString()
              .toLowerCase()
              .contains(searchText.toLowerCase()) ||
          account['number']
              .toString()
              .toLowerCase()
              .contains(searchText.toLowerCase());
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void addAccount() {
    final nameController = TextEditingController();
    final numberController = TextEditingController();
    final balanceController = TextEditingController();

    String accountType = 'Savings';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create New Account'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                      ),
                    ),
                    TextField(
                      controller: numberController,
                      decoration: const InputDecoration(
                        labelText: 'Account Number',
                      ),
                    ),
                    TextField(
                      controller: balanceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Initial Balance',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: accountType,
                      decoration: const InputDecoration(
                        labelText: 'Account Type',
                      ),
                      items: ['Savings', 'Current'].map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            accountType = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final number = numberController.text.trim();
                    final balanceText =
                        balanceController.text.trim();
                    final balance = double.tryParse(balanceText);

                    if (name.isEmpty ||
                        number.isEmpty ||
                        balance == null ||
                        !balance.isFinite ||
                        balance < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter valid account details'),
                        ),
                      );
                      return;
                    }

                    if (accounts.any(
                      (account) =>
                          account['number'].toString().toLowerCase() ==
                          number.toLowerCase(),
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Account number already exists'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      accounts.add({
                        'name': name,
                        'number': number,
                        'type': accountType,
                        'balance': balance,
                        'status': 'Active',
                      });
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Account created successfully'),
                      ),
                    );
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      numberController.dispose();
      balanceController.dispose();
    });
  }

  void toggleStatus(Map<String, dynamic> account) {
    setState(() {
      account['status'] =
          account['status'] == 'Active' ? 'Blocked' : 'Active';
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleAccounts = filteredAccounts;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Accounts: ${accounts.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton.icon(
              onPressed: addAccount,
              icon: const Icon(Icons.add),
              label: const Text('Add Account'),
            ),
          ],
        ),
        const SizedBox(height: 15),
        TextField(
          controller: searchController,
          onChanged: (value) {
            setState(() {
              searchText = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search account or customer...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: visibleAccounts.isEmpty
              ? const Center(child: Text('No accounts found'))
              : ListView.builder(
                  itemCount: visibleAccounts.length,
                  itemBuilder: (context, index) {
                    final account = visibleAccounts[index];
                    final isActive = account['status'] == 'Active';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFE3F2FD),
                            child: Icon(
                              Icons.account_balance,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          title: Text(
                            account['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Account: ${account['number']}\n'
                            'Type: ${account['type']}\n'
                            'Balance: \$${account['balance'].toStringAsFixed(2)}\n'
                            'Status: ${account['status']}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'status') {
                                toggleStatus(account);
                              } else if (value == 'delete') {
                                setState(() {
                                  accounts.remove(account);
                                });
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'status',
                                child: Text(
                                  isActive ? 'Block Account' : 'Activate Account',
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete Account'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}