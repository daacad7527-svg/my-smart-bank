import 'package:flutter/material.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() =>
      _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final List<Map<String, String>> customers = [
    {
      'name': 'Ahmed Mohamed',
      'email': 'ahmed@gmail.com',
      'account': 'SB-1001',
    },
    {
      'name': 'Fatima Ali',
      'email': 'fatima@gmail.com',
      'account': 'SB-1002',
    },
    {
      'name': 'Abdi Hassan',
      'email': 'abdi@gmail.com',
      'account': 'SB-1003',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Total Customers: ${customers.length}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: ListView.builder(
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(customer['name']!),
                  subtitle: Text(
                    '${customer['email']}\n'
                    'Account: ${customer['account']}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      setState(() {
                        customers.removeAt(index);
                      });
                    },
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