import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _firestore;

  TransactionService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> addTransaction(String uid, TransactionModel transaction) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .doc(transaction.id)
          .set(transaction.toJson());
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  Stream<List<TransactionModel>> getTransactions(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => TransactionModel.fromJson(doc.data()))
              .toList();
        });
  }
}
