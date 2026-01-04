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

      final bool amPayer = expense.payerUid == myUid;
      final bool amParticipant = expense.participantUids.contains(myUid);
      final bool hasIndividualAmounts =
          expense.individualAmounts != null &&
          expense.individualAmounts!.isNotEmpty;

      if (amPayer) {
        // I paid. Everyone else who participated owes me.
        for (var uid in expense.participantUids) {
          if (uid != myUid) {
            double amountOwed;
            if (hasIndividualAmounts) {
              amountOwed = expense.individualAmounts![uid] ?? 0.0;
            } else {
              amountOwed = expense.amount / expense.participantUids.length;
            }
            balances[uid] = (balances[uid] ?? 0) + amountOwed;
          }
        }
      } else if (amParticipant) {
        // Someone else paid, and I participated. I owe the payer.
        final payer = expense.payerUid;
        double amountIOwe;
        if (hasIndividualAmounts) {
          amountIOwe = expense.individualAmounts![myUid] ?? 0.0;
        } else {
          amountIOwe = expense.amount / expense.participantUids.length;
        }
        balances[payer] = (balances[payer] ?? 0) - amountIOwe;
      }
    }
    return balances;
  }
}
