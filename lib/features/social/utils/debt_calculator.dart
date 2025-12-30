import 'package:sync_wallet/features/social/models/shared_expense_model.dart';

class DebtCalculator {
  // Returns a map where key is the User ID and value is the net balance relative to 'myUid'.
  // Positive value: They owe me.
  // Negative value: I owe them.
  static Map<String, double> calculateDebts(
    List<SharedExpenseModel> expenses,
    String myUid,
  ) {
    final Map<String, double> balances = {};

    for (var expense in expenses) {
      if (expense.isSettled) continue;

      final double splitAmount =
          expense.amount / expense.participantUids.length;
      final bool amPayer = expense.payerUid == myUid;
      final bool amParticipant = expense.participantUids.contains(myUid);

      if (amPayer) {
        // I paid. Everyone else who participated owes me 'splitAmount'.
        for (var uid in expense.participantUids) {
          if (uid != myUid) {
            balances[uid] = (balances[uid] ?? 0) + splitAmount;
          }
        }
      } else if (amParticipant) {
        // Someone else paid, and I participated. I owe the payer 'splitAmount'.
        final payer = expense.payerUid;
        balances[payer] = (balances[payer] ?? 0) - splitAmount;
      }
    }
    return balances;
  }
}
