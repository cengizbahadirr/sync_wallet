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

  Stream<List<SharedExpenseModel>> getExpenses(String uid, {int limit = 50}) {
    return _firestore
        .collection('shared_expenses')
        .where('participantUids', arrayContains: uid)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .handleError((error) {
          // Log the raw error for debugging
          print('CRITICAL FIRESTORE ERROR in getExpenses: $error');
          if (error is FirebaseException) {
            print('Error Code: ${error.code}');
            print('Error Message: ${error.message}');
            // Throw to be caught by StreamBuilder
            throw error;
          }
          throw error;
        })
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SharedExpenseModel.fromJson(doc.data()))
              .toList();
        });
  }

  Future<void> settleDebt(String myUid, String friendUid) async {
    final batch = _firestore.batch();

    // Find all unsettled expenses involved with these two users
    // Note: Firestore queries have limitations. We need expenses where:
    // 1. isSettled == false
    // 2. participants contains myUid AND friendUid
    // Simple query: get all unsettled for me, filter in memory for friendUid, then batch update.

    final snapshot = await _firestore
        .collection('shared_expenses')
        .where('participantUids', arrayContains: myUid)
        .where('isSettled', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final participants = List<String>.from(data['participantUids']);

      if (participants.contains(friendUid)) {
        batch.update(doc.reference, {'isSettled': true});
      }
    }

    await batch.commit();
  }
}
