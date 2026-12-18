import '../models/transaction_model.dart';

class BankingResult {
  final bool success;
  final String message;
  final double newBalance;
  final BankTransaction? transaction;

  BankingResult({
    required this.success,
    required this.message,
    required this.newBalance,
    this.transaction,
  });
}

class BankingService {
  double _roundMoney(double amount) {
    return double.parse(amount.toStringAsFixed(2));
  }

  bool _validAmount(double amount) {
    return amount.isFinite && amount > 0;
  }

  // DEPOSIT
  BankingResult deposit({
    required String customerId,
    required double currentBalance,
    required double amount,
  }) {
    if (!_validAmount(amount) ||
        !currentBalance.isFinite ||
        currentBalance < 0) {
      return BankingResult(
        success: false,
        message: 'Enter a valid amount',
        newBalance: currentBalance,
      );
    }

    final newBalance = _roundMoney(currentBalance + amount);

    final transaction = BankTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerId: customerId,
      type: 'Deposit',
      amount: _roundMoney(amount),
      description: 'Virtual money deposited',
      date: DateTime.now(),
      status: 'Completed',
    );

    return BankingResult(
      success: true,
      message: 'Deposit successful',
      newBalance: newBalance,
      transaction: transaction,
    );
  }

  // WITHDRAW
  BankingResult withdraw({
    required String customerId,
    required double currentBalance,
    required double amount,
  }) {
    if (!_validAmount(amount) ||
        !currentBalance.isFinite ||
        currentBalance < 0) {
      return BankingResult(
        success: false,
        message: 'Enter a valid amount',
        newBalance: currentBalance,
      );
    }

    if (amount > currentBalance) {
      return BankingResult(
        success: false,
        message: 'Insufficient balance',
        newBalance: currentBalance,
      );
    }

    final newBalance = _roundMoney(currentBalance - amount);

    final transaction = BankTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerId: customerId,
      type: 'Withdraw',
      amount: _roundMoney(amount),
      description: 'Virtual money withdrawn',
      date: DateTime.now(),
      status: 'Completed',
    );

    return BankingResult(
      success: true,
      message: 'Withdrawal successful',
      newBalance: newBalance,
      transaction: transaction,
    );
  }

  // TRANSFER
  BankingResult transfer({
    required String customerId,
    required double currentBalance,
    required double amount,
    required String recipientAccount,
  }) {
    if (!_validAmount(amount) ||
        !currentBalance.isFinite ||
        currentBalance < 0) {
      return BankingResult(
        success: false,
        message: 'Enter a valid amount',
        newBalance: currentBalance,
      );
    }

    if (recipientAccount.trim().isEmpty) {
      return BankingResult(
        success: false,
        message: 'Enter recipient account number',
        newBalance: currentBalance,
      );
    }

    if (amount > currentBalance) {
      return BankingResult(
        success: false,
        message: 'Insufficient balance',
        newBalance: currentBalance,
      );
    }

    final newBalance = _roundMoney(currentBalance - amount);

    final transaction = BankTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerId: customerId,
      type: 'Transfer',
      amount: _roundMoney(amount),
      description: 'Virtual transfer to ${recipientAccount.trim()}',
      date: DateTime.now(),
      status: 'Completed',
    );

    return BankingResult(
      success: true,
      message: 'Transfer successful',
      newBalance: newBalance,
      transaction: transaction,
    );
  }
}