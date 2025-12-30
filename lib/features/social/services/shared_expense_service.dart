import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';

class SharedExpenseService {
  final FirebaseFirestore _firestore;

  SharedExpenseService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> createExpense(SharedExpenseModel expense) async {
    try {
      // Use set instead of add to control the ID if needed, or stick to provided ID
      await _firestore
          .collection('shared_expenses')
          .doc(expense.id)
          .set(expense.toJson());
    } catch (e) {
      throw Exception('Failed to create shared expense: $e');
    }
  }

  Stream<List<SharedExpenseModel>> getExpenses(String uid) {
    return _firestore
        .collection('shared_expenses')
        .where('participantUids', arrayContains: uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SharedExpenseModel.fromJson(doc.data()))
              .toList();
        });
  }
}
