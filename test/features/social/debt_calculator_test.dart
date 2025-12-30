import 'package:flutter_test/flutter_test.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';
import 'package:sync_wallet/features/social/utils/debt_calculator.dart';

void main() {
  group('DebtCalculator', () {
    final myUid = 'me';
    final otherUid = 'other';
    final thirdUid = 'third';

    test('should return positive balance when I pay for other', () {
      final expense = SharedExpenseModel(
        id: '1',
        title: 'Lunch',
        amount: 100,
        payerUid: myUid,
        participantUids: [myUid, otherUid],
        date: DateTime.now(),
      );

      final balances = DebtCalculator.calculateDebts([expense], myUid);
      // Total 100, split 2 ways = 50 each.
      // I paid 100. My share is 50. Other owes me 50.
      expect(balances[otherUid], 50.0);
    });

    test('should return negative balance when other pays for me', () {
      final expense = SharedExpenseModel(
        id: '2',
        title: 'Dinner',
        amount: 200,
        payerUid: otherUid,
        participantUids: [myUid, otherUid],
        date: DateTime.now(),
      );

      final balances = DebtCalculator.calculateDebts([expense], myUid);
      // Total 200, split 2 ways = 100 each.
      // Other paid. I owe 100.
      expect(balances[otherUid], -100.0);
    });

    test('should calculate complex scenario with multiple expenses', () {
      final expenses = [
        // I checked out 100 for me and Other. Other owes me 50.
        SharedExpenseModel(
          id: '1',
          title: '1',
          amount: 100,
          payerUid: myUid,
          participantUids: [myUid, otherUid],
          date: DateTime.now(),
        ),
        // Other checked out 60 for me and Other. I owe Other 30.
        SharedExpenseModel(
          id: '2',
          title: '2',
          amount: 60,
          payerUid: otherUid,
          participantUids: [myUid, otherUid],
          date: DateTime.now(),
        ),
      ];

      final balances = DebtCalculator.calculateDebts(expenses, myUid);
      // Net: +50 - 30 = +20. Other owes me 20.
      expect(balances[otherUid], 20.0);
    });

    test('should handle 3 people split', () {
      // I pay 300 for Me, Other, Third.
      // Split = 100.
      // Other owes me 100. Third owes me 100.
      final expense = SharedExpenseModel(
        id: '3',
        title: 'Party',
        amount: 300,
        payerUid: myUid,
        participantUids: [myUid, otherUid, thirdUid],
        date: DateTime.now(),
      );

      final balances = DebtCalculator.calculateDebts([expense], myUid);
      expect(balances[otherUid], 100.0);
      expect(balances[thirdUid], 100.0);
    });

    test('should ignore settled expenses', () {
      final expense = SharedExpenseModel(
        id: '4',
        title: 'Settled',
        amount: 100,
        payerUid: myUid,
        participantUids: [myUid, otherUid],
        date: DateTime.now(),
        isSettled: true, // This should be ignored
      );

      final balances = DebtCalculator.calculateDebts([expense], myUid);
      expect(balances.isEmpty, true);
    });
  });
}
