import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transaction_model.dart';

class TransferService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<BankTransaction> transferMoney({
    required String recipientAccount,
    required double amount,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    if (recipientAccount.trim().isEmpty) {
      throw Exception('Enter recipient account number');
    }

    if (!amount.isFinite || amount <= 0) {
      throw Exception('Enter a valid amount');
    }

    // Sender
    final senderRef = _firestore
        .collection('customers')
        .doc(user.uid);

    // Find recipient by account number
    final recipientQuery = await _firestore
        .collection('customers')
        .where(
          'accountNumber',
          isEqualTo: recipientAccount.trim(),
        )
        .limit(1)
        .get();

    if (recipientQuery.docs.isEmpty) {
      throw Exception('Recipient account not found');
    }

    final recipientDoc = recipientQuery.docs.first;

    final recipientRef = _firestore
        .collection('customers')
        .doc(recipientDoc.id);

    if (recipientDoc.id == user.uid) {
      throw Exception('You cannot transfer to your own account');
    }

    // Create transaction document
    final transactionRef =
        _firestore.collection('transactions').doc();

    late BankTransaction bankTransaction;

    // Firestore atomic transaction
    await _firestore.runTransaction((firestoreTransaction) async {
      // Read sender and recipient
      final senderSnapshot =
          await firestoreTransaction.get(senderRef);

      final recipientSnapshot =
          await firestoreTransaction.get(recipientRef);

      if (!senderSnapshot.exists) {
        throw Exception('Sender account not found');
      }

      if (!recipientSnapshot.exists) {
        throw Exception('Recipient account not found');
      }

      final senderData = senderSnapshot.data()!;
      final recipientData = recipientSnapshot.data()!;

      final senderBalance =
          (senderData['balance'] ?? 0).toDouble();

      final recipientBalance =
          (recipientData['balance'] ?? 0).toDouble();

      if (senderBalance < amount) {
        throw Exception('Insufficient balance');
      }

      final newSenderBalance = senderBalance - amount;
      final newRecipientBalance = recipientBalance + amount;

      // Update sender balance
      firestoreTransaction.update(senderRef, {
        'balance': newSenderBalance,
      });

      // Update recipient balance
      firestoreTransaction.update(recipientRef, {
        'balance': newRecipientBalance,
      });

      // Create transaction history
      bankTransaction = BankTransaction(
        id: transactionRef.id,
        customerId: user.uid,
        type: 'Transfer',
        amount: amount,
        description:
            'Transfer to ${recipientData['accountNumber']}',
        date: DateTime.now(),
        status: 'Completed',
      );

      firestoreTransaction.set(
        transactionRef,
        bankTransaction.toMap(),
      );
    });

    return bankTransaction;
  }
}