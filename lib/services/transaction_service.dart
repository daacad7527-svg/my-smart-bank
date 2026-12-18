import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // SAVE TRANSACTION AND UPDATE CUSTOMER BALANCE
  Future<void> saveTransactionAndBalance({
    required BankTransaction transaction,
    required double newBalance,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    if (transaction.customerId != user.uid) {
      throw Exception('Invalid customer ID');
    }

    if (!newBalance.isFinite || newBalance < 0) {
      throw Exception('Invalid balance');
    }

    final transactionRef = _firestore
        .collection('transactions')
        .doc(transaction.id);

    final customerRef = _firestore
        .collection('customers')
        .doc(user.uid);

    final batch = _firestore.batch();

    batch.set(
      transactionRef,
      transaction.toMap(),
    );

    batch.update(
      customerRef,
      {
        'balance': newBalance,
      },
    );

    await batch.commit();
  }

  // GET CUSTOMER TRANSACTIONS
  Stream<List<BankTransaction>> getTransactions() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return _firestore
        .collection('transactions')
        .where('customerId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final transactions = snapshot.docs.map((doc) {
        return BankTransaction.fromMap(doc.data());
      }).toList();

      transactions.sort(
        (a, b) => b.date.compareTo(a.date),
      );

      return transactions;
    });
  }
}