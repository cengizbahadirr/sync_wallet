import 'package:flutter_test/flutter_test.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';

void main() {
  group('TransactionModel', () {
    test('should create valid transaction', () {
      final transaction = TransactionModel(
        id: '1',
        amount: 100.0,
        category: 'Food',
        date: DateTime(2023, 1, 1),
        type: 'expense',
      );
      expect(transaction.amount, 100.0);
    });

    test('should throw assertion error if amount is negative', () {
      expect(
        () => TransactionModel(
          id: '1',
          amount: -50.0,
          category: 'Food',
          date: DateTime.now(),
          type: 'expense',
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('should throw assertion error if category is empty', () {
      expect(
        () => TransactionModel(
          id: '1',
          amount: 50.0,
          category: '',
          date: DateTime.now(),
          type: 'expense',
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('fromJson should return valid model', () {
      final json = {
        'id': '123',
        'amount': 50.5,
        'category': 'Transport',
        'date': '2023-01-01T10:00:00.000',
        'type': 'expense',
        'description': 'Bus ticket',
      };

      final model = TransactionModel.fromJson(json);
      expect(model.id, '123');
      expect(model.amount, 50.5);
      expect(model.description, 'Bus ticket');
    });

    test('toJson should return valid map', () {
       final date = DateTime(2023, 1, 1, 10, 0, 0);
       final transaction = TransactionModel(
        id: '1',
        amount: 100.0,
        category: 'Food',
        date: date,
        type: 'expense',
      );

      final json = transaction.toJson();
      expect(json['amount'], 100.0);
      expect(json['date'], date.toIso8601String());
    });
  });
}
