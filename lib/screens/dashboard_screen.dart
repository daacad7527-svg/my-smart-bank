import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/transaction_model.dart';
import '../models/customer_model.dart';
import '../services/banking_services.dart';
import '../services/transaction_service.dart';

import 'account_details_screen.dart';
import 'edit_profile_screen.dart';
import 'sittings_screen.dart';
import 'notifications_screen.dart';
import 'help_support_screen.dart';
import 'change_password_screen.dart';
import 'two_factor_screen.dart';

const Color primaryBlue = Color(0xFF1565C0);
const Color darkBlue = Color(0xFF0D47A1);
const Color backgroundBlue = Color(0xFFF5F8FF);

// ======================================================
// DASHBOARD SCREEN
// ======================================================

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  double balance = 0.0;

  bool isBalanceVisible = true;
  bool isLoadingCustomer = true;

  String customerError = '';

  final BankingService bankingService = BankingService();

  final TransactionService transactionService =
      TransactionService();

  late Stream<List<BankTransaction>> transactionsStream;

  Customer customer = Customer(
    id: '',
    fullName: 'Loading...',
    email: '',
    phone: '',
    accountNumber: '',
    balance: 0,
    accountType: 'Savings',
  );

  @override
  void initState() {
    super.initState();

    transactionsStream =
        transactionService.getTransactions();

    loadCustomerData();
  }

  // LOAD CUSTOMER FROM FIRESTORE

  Future<void> loadCustomerData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('User is not logged in');
      }

      final document = await FirebaseFirestore.instance
          .collection('customers')
          .doc(user.uid)
          .get();

      if (!document.exists || document.data() == null) {
        throw Exception('Customer profile not found');
      }

      final loadedCustomer =
          Customer.fromMap(document.data()!);

      if (!mounted) return;

      setState(() {
        customer = loadedCustomer;
        balance = loadedCustomer.balance;
        isLoadingCustomer = false;
        customerError = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCustomer = false;
        customerError = e.toString();
      });
    }
  }

  // OPEN MONEY ACTION AND SAVE TO FIRESTORE

  Future<void> openMoneyAction(String type) async {
    final result = await Navigator.push<BankingResult>(
      context,
      MaterialPageRoute(
        builder: (context) => MoneyActionScreen(
          type: type,
          currentBalance: balance,
          customerId: customer.id,
          bankingService: bankingService,
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      if (result.transaction == null) {
        throw Exception('Transaction information is missing');
      }

      // SAVE TRANSACTION AND UPDATE BALANCE

      await transactionService.saveTransactionAndBalance(
        transaction: result.transaction!,
        newBalance: result.newBalance,
      );

      if (!mounted) return;

      setState(() {
        balance = result.newBalance;

        customer = Customer(
          id: customer.id,
          fullName: customer.fullName,
          email: customer.email,
          phone: customer.phone,
          accountNumber: customer.accountNumber,
          balance: result.newBalance,
          accountType: customer.accountType,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${result.message}. Balance updated successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaction failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // EDIT PROFILE

  Future<void> editProfile() async {
    final updatedCustomer = await Navigator.push<Customer>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          customer: customer,
        ),
      ),
    );

    if (!mounted || updatedCustomer == null) return;

    setState(() {
      customer = Customer(
        id: updatedCustomer.id,
        fullName: updatedCustomer.fullName,
        email: updatedCustomer.email,
        phone: updatedCustomer.phone,
        accountNumber: updatedCustomer.accountNumber,
        balance: balance,
        accountType: updatedCustomer.accountType,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BankTransaction>>(
      stream: transactionsStream,
      builder: (context, transactionSnapshot) {
        final transactions =
            transactionSnapshot.data ?? <BankTransaction>[];

        final pages = [
          HomePage(
            balance: balance,
            transactions: transactions,
            onAction: openMoneyAction,
            customer: customer,
            isBalanceVisible: isBalanceVisible,
            onToggleBalance: () {
              setState(() {
                isBalanceVisible = !isBalanceVisible;
              });
            },
          ),
          TransactionsPage(
            transactions: transactions,
            isLoading: transactionSnapshot.connectionState ==
                ConnectionState.waiting,
          ),
          const CardsPage(),
          ProfilePage(
            customer: customer,
            onEdit: editProfile,
          ),
        ];

        return Scaffold(
          backgroundColor: backgroundBlue,
          body: SafeArea(
            child: isLoadingCustomer
                ? const Center(
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
                  )
                : customerError.isNotEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 55,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 15),
                              const Text(
                                'Unable to load customer profile',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                customerError,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: loadCustomerData,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : transactionSnapshot.hasError
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Unable to load transactions:\n'
                                '${transactionSnapshot.error}',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : pages[selectedIndex],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            selectedItemColor: primaryBlue,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'Transactions',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.credit_card_outlined),
                label: 'Cards',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// HOME PAGE
// ======================================================

class HomePage extends StatelessWidget {
  final double balance;
  final List<BankTransaction> transactions;
  final Function(String) onAction;
  final Customer customer;
  final bool isBalanceVisible;
  final VoidCallback onToggleBalance;

  const HomePage({
    super.key,
    required this.balance,
    required this.transactions,
    required this.onAction,
    required this.customer,
    required this.isBalanceVisible,
    required this.onToggleBalance,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back,',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      customer.fullName,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const NotificationsScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: primaryBlue,
                  size: 28,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // BALANCE CARD

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryBlue, darkBlue],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Balance',
                      style: TextStyle(color: Colors.white70),
                    ),
                    IconButton(
                      onPressed: onToggleBalance,
                      icon: Icon(
                        isBalanceVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  isBalanceVisible
                      ? '\$${balance.toStringAsFixed(2)}'
                      : '••••••',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'SmartBank Account',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 5),
                Text(
                  customer.accountNumber,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ACCOUNT SUMMARY

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 18),
                _accountInfoRow(
                  'Account Number',
                  customer.accountNumber,
                  Icons.account_balance,
                ),
                const Divider(height: 25),
                _accountInfoRow(
                  'Account Type',
                  customer.accountType,
                  Icons.savings,
                ),
                const Divider(height: 25),
                _accountInfoRow(
                  'Account Status',
                  'Active',
                  Icons.verified,
                  valueColor: Colors.green,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              QuickActionButton(
                icon: Icons.add,
                title: 'Deposit',
                color: Colors.green,
                onTap: () => onAction('Deposit'),
              ),
              QuickActionButton(
                icon: Icons.remove,
                title: 'Withdraw',
                color: Colors.orange,
                onTap: () => onAction('Withdraw'),
              ),
              QuickActionButton(
                icon: Icons.send,
                title: 'Transfer',
                color: primaryBlue,
                onTap: () => onAction('Transfer'),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          if (transactions.isEmpty)
            const Text('No transactions yet')
          else
            ...transactions.take(3).map(
              (transaction) => TransactionItem(
                transaction: transaction,
              ),
            ),
        ],
      ),
    );
  }
}

// ======================================================
// ACCOUNT INFO ROW
// ======================================================

Widget _accountInfoRow(
  String title,
  String value,
  IconData icon, {
  Color? valueColor,
}) {
  return Row(
    children: [
      Icon(icon, color: primaryBlue, size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            color: valueColor ?? darkBlue,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

// ======================================================
// QUICK ACTION BUTTON
// ======================================================

class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 95,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// MONEY ACTION SCREEN
// ======================================================

class MoneyActionScreen extends StatefulWidget {
  final String type;
  final double currentBalance;
  final String customerId;
  final BankingService bankingService;

  const MoneyActionScreen({
    super.key,
    required this.type,
    required this.currentBalance,
    required this.customerId,
    required this.bankingService,
  });

  @override
  State<MoneyActionScreen> createState() =>
      _MoneyActionScreenState();
}

class _MoneyActionScreenState
    extends State<MoneyActionScreen> {
  final amountController = TextEditingController();
  final accountController = TextEditingController();

  @override
  void dispose() {
    amountController.dispose();
    accountController.dispose();
    super.dispose();
  }

  void submitAction() {
    final amount = double.tryParse(
      amountController.text.trim(),
    );

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
        ),
      );
      return;
    }

    late BankingResult result;

    if (widget.type == 'Deposit') {
      result = widget.bankingService.deposit(
        customerId: widget.customerId,
        currentBalance: widget.currentBalance,
        amount: amount,
      );
    } else if (widget.type == 'Withdraw') {
      result = widget.bankingService.withdraw(
        customerId: widget.customerId,
        currentBalance: widget.currentBalance,
        amount: amount,
      );
    } else {
      if (accountController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter recipient account number'),
          ),
        );
        return;
      }

      result = widget.bankingService.transfer(
        customerId: widget.customerId,
        currentBalance: widget.currentBalance,
        amount: amount,
        recipientAccount: accountController.text.trim(),
      );
    }

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isTransfer = widget.type == 'Transfer';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.type),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      backgroundColor: backgroundBlue,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.type} Money',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Amount (USD)',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            if (isTransfer) ...[
              const SizedBox(height: 20),
              TextField(
                controller: accountController,
                decoration: InputDecoration(
                  labelText: 'Recipient Account Number',
                  prefixIcon: const Icon(Icons.account_box),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Current balance: '
              '\$${widget.currentBalance.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.grey),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: submitAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: Text('Confirm ${widget.type}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// TRANSACTION ITEM
// ======================================================

class TransactionItem extends StatelessWidget {
  final BankTransaction transaction;

  const TransactionItem({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.type == 'Deposit';

    final date =
        '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isCredit
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            child: Icon(
              isCredit
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: isCredit ? Colors.green : Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.type,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.description,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? '+' : '-'}'
            '\$${transaction.amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: isCredit ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TRANSACTIONS PAGE
// ======================================================

class TransactionsPage extends StatelessWidget {
  final List<BankTransaction> transactions;
  final bool isLoading;

  const TransactionsPage({
    super.key,
    required this.transactions,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        title: const Text('Transactions'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryBlue,
              ),
            )
          : transactions.isEmpty
              ? const Center(
                  child: Text('No transactions yet'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    return TransactionItem(
                      transaction: transactions[index],
                    );
                  },
                ),
    );
  }
}

// ======================================================
// CARDS PAGE
// ======================================================

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  bool isFrozen = false;
  bool isNumberVisible = false;
  bool hasCard = true;

  final String cardHolder = 'SMARTBANK CUSTOMER';
  final String cardNumber = '4532 7890 1234 2026';
  final String expiryDate = '12/29';

  void toggleFreeze() {
    setState(() {
      isFrozen = !isFrozen;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFrozen
              ? 'Your demo card has been frozen'
              : 'Your demo card is now active',
        ),
        backgroundColor:
            isFrozen ? Colors.orange : Colors.green,
      ),
    );
  }

  void showCardDetails() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Card Details',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              detailRow('Card Holder', cardHolder),
              detailRow('Card Number', cardNumber),
              detailRow('Card Type', 'VISA'),
              detailRow('Expiry Date', expiryDate),
              detailRow(
                'Card Status',
                isFrozen ? 'Frozen' : 'Active',
                valueColor:
                    isFrozen ? Colors.orange : Colors.green,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget detailRow(
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valueColor ?? darkBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void requestNewCard() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Request New Card'),
          content: const Text(
            'Do you want to request a new SmartBank demo card?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  hasCard = true;
                  isFrozen = false;
                  isNumberVisible = false;
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Demo card request submitted successfully',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        title: const Text('My Cards'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Manage Your Cards',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkBlue,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'View and manage your SmartBank card.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),

            if (hasCard) ...[
              GestureDetector(
                onTap: showCardDetails,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(23),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isFrozen
                          ? [
                              Colors.blueGrey,
                              Colors.blueGrey.shade900,
                            ]
                          : [
                              primaryBlue,
                              darkBlue,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(
                            Icons.credit_card,
                            color: Colors.white,
                            size: 35,
                          ),
                          Text(
                            isFrozen ? 'FROZEN' : 'ACTIVE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 35),
                      Text(
                        isNumberVisible
                            ? cardNumber
                            : '**** **** **** 2026',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CARD HOLDER',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                cardHolder,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'VISA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Tap card to view details',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              cardAction(
                icon: isNumberVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
                title: isNumberVisible
                    ? 'Hide Card Number'
                    : 'Show Card Number',
                subtitle: 'Protect your card information',
                onTap: () {
                  setState(() {
                    isNumberVisible = !isNumberVisible;
                  });
                },
              ),

              cardAction(
                icon: Icons.info_outline,
                title: 'View Card Details',
                subtitle: 'See your card information',
                onTap: showCardDetails,
              ),

              cardAction(
                icon: isFrozen
                    ? Icons.lock_open
                    : Icons.ac_unit,
                title: isFrozen
                    ? 'Unfreeze Card'
                    : 'Freeze Card',
                subtitle: isFrozen
                    ? 'Reactivate your demo card'
                    : 'Temporarily freeze your demo card',
                color: isFrozen ? Colors.green : Colors.orange,
                onTap: toggleFreeze,
              ),
            ] else ...[
              const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.credit_card_off,
                      size: 70,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'No Card Available',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: requestNewCard,
                icon: const Icon(Icons.add_card),
                label: const Text('Request New Card'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Demo card only. Not connected to a real payment network.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget cardAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color color = primaryBlue,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ======================================================
// PROFILE PAGE
// ======================================================

class ProfilePage extends StatelessWidget {
  final Customer customer;
  final VoidCallback onEdit;

  const ProfilePage({
    super.key,
    required this.customer,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 45,
            child: Icon(Icons.person, size: 45),
          ),
          const SizedBox(height: 15),
          Center(
            child: Text(
              customer.fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 25),

          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(customer.email),
          ),

          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Phone Number'),
            subtitle: Text(customer.phone),
          ),

          ListTile(
            leading: const Icon(Icons.account_balance_outlined),
            title: const Text('Account Number'),
            subtitle: Text(customer.accountNumber),
          ),

          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Account Details'),
            subtitle: const Text(
              'View your account information',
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
                      const AccountDetailsScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.edit,
              color: primaryBlue,
            ),
            title: const Text('Edit Profile'),
            subtitle: const Text(
              'Update your personal information',
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: onEdit,
          ),

          ListTile(
            leading: const Icon(
              Icons.lock_outline,
              color: primaryBlue,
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

          ListTile(
            leading: const Icon(
              Icons.verified_user_outlined,
              color: primaryBlue,
            ),
            title: const Text(
              'Two-Factor Authentication',
            ),
            subtitle: const Text(
              'Add extra security to your account',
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
                      const TwoFactorScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.settings_outlined,
              color: primaryBlue,
            ),
            title: const Text('Settings'),
            subtitle: const Text(
              'Manage app preferences',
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
                      const SettingsScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.help_outline,
              color: primaryBlue,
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

          ListTile(
            leading: const Icon(
              Icons.notifications_outlined,
              color: primaryBlue,
            ),
            title: const Text('Notifications'),
            subtitle: const Text(
              'View your account notifications',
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
                      const NotificationsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}