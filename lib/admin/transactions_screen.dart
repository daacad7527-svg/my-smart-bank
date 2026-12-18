import 'package:flutter/material.dart';

class AdminTransaction {
  final String id;
  final String customer;
  final String type;
  final double amount;
  final String date;
  final String status;

  AdminTransaction({
    required this.id,
    required this.customer,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
  });
}

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState
    extends State<TransactionsScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'All';

  final List<AdminTransaction> transactions = [
    AdminTransaction(
      id: 'TRX-1001',
      customer: 'Ahmed Mohamed',
      type: 'Deposit',
      amount: 500,
      date: '16 Dec 2026',
      status: 'Completed',
    ),
    AdminTransaction(
      id: 'TRX-1002',
      customer: 'Fatima Ali',
      type: 'Withdraw',
      amount: 120,
      date: '16 Dec 2026',
      status: 'Pending',
    ),
    AdminTransaction(
      id: 'TRX-1003',
      customer: 'Abdi Hassan',
      type: 'Transfer',
      amount: 250,
      date: '15 Dec 2026',
      status: 'Completed',
    ),
    AdminTransaction(
      id: 'TRX-1004',
      customer: 'Maryan Omar',
      type: 'Deposit',
      amount: 300,
      date: '15 Dec 2026',
      status: 'Failed',
    ),
  ];

  List<AdminTransaction> get filteredTransactions {
    return transactions.where((transaction) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          transaction.customer.toLowerCase().contains(query) ||
          transaction.id.toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          transaction.status == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void showDetails(AdminTransaction transaction) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Transaction Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Transaction ID: ${transaction.id}'),
              const SizedBox(height: 10),
              Text('Customer: ${transaction.customer}'),
              const SizedBox(height: 10),
              Text('Type: ${transaction.type}'),
              const SizedBox(height: 10),
              Text('Amount: \$${transaction.amount.toStringAsFixed(2)}'),
              const SizedBox(height: 10),
              Text('Date: ${transaction.date}'),
              const SizedBox(height: 10),
              Text('Status: ${transaction.status}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedTransactions = filteredTransactions;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transactions Management',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'View and monitor all bank transactions.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 22),

          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search customer or transaction ID',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: selectedFilter,
            decoration: InputDecoration(
              labelText: 'Filter by status',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: [
              'All',
              'Completed',
              'Pending',
              'Failed',
            ].map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(status),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedFilter = value!;
              });
            },
          ),

          const SizedBox(height: 20),

          Text(
            'Total Records: ${displayedTransactions.length}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: displayedTransactions.isEmpty
                ? const Center(
                    child: Text('No transactions found.'),
                  )
                : ListView.builder(
                    itemCount: displayedTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction =
                          displayedTransactions[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                const Color(0xFFE3F2FD),
                            child: Icon(
                              transaction.type == 'Deposit'
                                  ? Icons.arrow_downward
                                  : transaction.type == 'Withdraw'
                                      ? Icons.arrow_upward
                                      : Icons.swap_horiz,
                              color: const Color(0xFF1565C0),
                            ),
                          ),
                          title: Text(
                            transaction.customer,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${transaction.id}\n'
                            '${transaction.type} • ${transaction.date}',
                          ),
                          isThreeLine: true,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${transaction.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                transaction.status,
                                style: TextStyle(
                                  color: statusColor(
                                    transaction.status,
                                  ),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          onTap: () => showDetails(transaction),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}