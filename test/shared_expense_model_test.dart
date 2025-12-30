import 'package:flutter_test/flutter_test.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';

void main() {
  group('SharedExpenseModel', () {
    test('should create valid shared expense', () {
      final expense = SharedExpenseModel(
        id: '1',
        title: 'Dinner',
        amount: 200.0,
        payerUid: 'user1',
        participantUids: ['user1', 'user2'],
        date: DateTime(2023, 1, 1),
      );
      expect(expense.amount, 200.0);
      expect(expense.isSettled, false);
    });

    test('should throw assertion error if participants empty', () {
       expect(
        () => SharedExpenseModel(
          id: '1',
          title: 'Dinner',
          amount: 200.0,
          payerUid: 'user1',
          participantUids: [],
          date: DateTime.now(),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('fromJson should return valid model', () {
      final json = {
        'id': '99',
        'title': 'Lunch',
        'amount': 150.0,
        'payerUid': 'userA',
        'participantUids': ['userA', 'userB'],
        'date': '2023-01-01T12:00:00.000',
        'isSettled': true,
      };

      final model = SharedExpenseModel.fromJson(json);
      expect(model.title, 'Lunch');
      expect(model.participantUids.length, 2);
      expect(model.isSettled, true);
    });

    test('toJson should return valid map', () {
      final date = DateTime(2023, 1, 1);
      final expense = SharedExpenseModel(
        id: '1',
        title: 'Dinner',
        amount: 200.0,
        payerUid: 'user1',
        participantUids: ['user1', 'user2'],
        date: date,
      );

      final json = expense.toJson();
      expect(json['title'], 'Dinner');
      expect(json['participantUids'], ['user1', 'user2']);
    });
  });
}
