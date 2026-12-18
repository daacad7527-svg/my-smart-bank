import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transaction_model.dart';
import 'banking_services.dart';

class WithdrawService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<BankingResult> withdrawMoney({
    required String customerId,
    required double amount,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    if (user.uid != customerId) {
      throw Exception('Invalid customer account');
    }

    if (!amount.isFinite || amount <= 0) {
      throw Exception('Enter a valid amount');
    }

    final customerRef = _firestore
        .collection('customers')
        .doc(user.uid);

    final transactionRef = _firestore
        .collection('transactions')
        .doc();

    late double newBalance;
    late BankTransaction bankTransaction;

    await _firestore.runTransaction((firestoreTransaction) async {
      final customerSnapshot =
          await firestoreTransaction.get(customerRef);

      if (!customerSnapshot.exists) {
        throw Exception('Customer account not found');
      }

      final customerData = customerSnapshot.data()!;

      final currentBalance =
          (customerData['balance'] ?? 0).toDouble();

      if (!currentBalance.isFinite || currentBalance < 0) {
        throw Exception('Invalid account balance');
      }

      if (amount > currentBalance) {
        throw Exception('Insufficient balance');
      }

      newBalance = currentBalance - amount;

      firestoreTransaction.update(customerRef, {
        'balance': newBalance,
      });

      bankTransaction = BankTransaction(
        id: transactionRef.id,
        customerId: user.uid,
        type: 'Withdraw',
        amount: amount,
        description: 'Money withdrawn',
        date: DateTime.now(),
        status: 'Completed',
      );

      firestoreTransaction.set(
        transactionRef,
        bankTransaction.toMap(),
      );
    });

    return BankingResult(
      success: true,
      message: 'Withdrawal successful',
      newBalance: newBalance,
      transaction: bankTransaction,
    );
  }
}