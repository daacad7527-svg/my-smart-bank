import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/banking_services.dart';
import '../services/transfer_service.dart';

const Color moneyPrimaryBlue = Color(0xFF1565C0);
const Color moneyDarkBlue = Color(0xFF0D47A1);
const Color moneyBackground = Color(0xFFF5F8FF);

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
  final _formKey = GlobalKey<FormState>();

  final TextEditingController amountController =
      TextEditingController();

  final TextEditingController accountController =
      TextEditingController();

  final TransferService transferService = TransferService();

  bool isProcessing = false;

  String? errorMessage;

  bool get isTransfer => widget.type == 'Transfer';

  @override
  void dispose() {
    amountController.dispose();
    accountController.dispose();
    super.dispose();
  }

  Future<void> submitAction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.parse(
      amountController.text.trim(),
    );

    setState(() {
      isProcessing = true;
      errorMessage = null;
    });

    try {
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
        // FIRESTORE TRANSFER
        final transaction =
            await transferService.transferMoney(
          recipientAccount: accountController.text.trim(),
          amount: amount,
        );

        // Read updated sender balance
        final customerSnapshot =
            await FirebaseFirestore.instance
                .collection('customers')
                .doc(widget.customerId)
                .get();

        final updatedBalance =
            (customerSnapshot.data()?['balance'] ?? 0)
                .toDouble();

        result = BankingResult(
          success: true,
          message: 'Transfer successful',
          newBalance: updatedBalance,
          transaction: transaction,
        );
      }

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          errorMessage = result.message;
          isProcessing = false;
        });
        return;
      }

      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isProcessing = false;
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }

    final amount = double.tryParse(value.trim());

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      return 'Enter a valid amount';
    }

    if (widget.type != 'Deposit' &&
        amount > widget.currentBalance) {
      return 'Insufficient balance';
    }

    return null;
  }

  String? validateAccount(String? value) {
    if (!isTransfer) return null;

    if (value == null || value.trim().isEmpty) {
      return 'Enter recipient account number';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.type == 'Deposit'
        ? Icons.add_circle_outline
        : widget.type == 'Withdraw'
            ? Icons.remove_circle_outline
            : Icons.send_outlined;

    final actionColor = widget.type == 'Deposit'
        ? Colors.green
        : widget.type == 'Withdraw'
            ? Colors.orange
            : moneyPrimaryBlue;

    return Scaffold(
      backgroundColor: moneyBackground,
      appBar: AppBar(
        title: Text(widget.type),
        backgroundColor: moneyPrimaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor:
                      actionColor.withOpacity(0.12),
                  child: Icon(
                    icon,
                    color: actionColor,
                    size: 42,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  '${widget.type} Virtual Money',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: moneyDarkBlue,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: Text(
                  'SmartBank Demo Transaction',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // CURRENT BALANCE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      moneyPrimaryBlue,
                      moneyDarkBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Balance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${widget.currentBalance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Enter Amount',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: validateAmount,
                decoration: InputDecoration(
                  hintText: '0.00',
                  labelText: 'Amount (USD)',
                  prefixIcon:
                      const Icon(Icons.attach_money),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: Colors.black12,
                    ),
                  ),
                ),
              ),

              if (isTransfer) ...[
                const SizedBox(height: 22),
                const Text(
                  'Recipient Account',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: accountController,
                  validator: validateAccount,
                  decoration: InputDecoration(
                    hintText: 'Enter account number',
                    labelText: 'Recipient Account Number',
                    prefixIcon:
                        const Icon(Icons.account_box_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(
                        color: Colors.black12,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 25),

              // ERROR MESSAGE
              if (errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // DEMO NOTICE
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This is virtual demo money. '
                        'It has no real monetary value.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // CONFIRM BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      isProcessing ? null : submitAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: actionColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Confirm ${widget.type}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}