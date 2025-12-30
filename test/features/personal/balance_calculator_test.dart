import 'package:flutter_test/flutter_test.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';
import 'package:sync_wallet/features/personal/utils/balance_calculator.dart';

void main() {
  group('BalanceCalculator', () {
    final transactions = [
      TransactionModel(
        id: '1',
        amount: 100,
        category: 'Salary',
        date: DateTime.now(),
        type: 'income',
      ),
      TransactionModel(
        id: '2',
        amount: 50,
        category: 'Food',
        date: DateTime.now(),
        type: 'expense',
      ),
      TransactionModel(
        id: '3',
        amount: 20,
        category: 'Transport',
        date: DateTime.now(),
        type: 'expense',
      ),
      TransactionModel(
        id: '4',
        amount: 30,
        category: 'Food',
        date: DateTime.now(),
        type: 'expense',
      ),
    ];

    test('calculateNetBalance should return income - expense', () {
      expect(
        BalanceCalculator.calculateNetBalance(transactions),
        0.0,
      ); // 100 - (50+20+30) = 0
    });

    test('calculateTotalIncome should return total income', () {
      expect(BalanceCalculator.calculateTotalIncome(transactions), 100.0);
    });

    test('calculateTotalExpense should return total expense', () {
      expect(BalanceCalculator.calculateTotalExpense(transactions), 100.0);
    });

    test('calculateCategoryTotals should aggregate expenses by category', () {
      final totals = BalanceCalculator.calculateCategoryTotals(transactions);
      expect(totals['Food'], 80.0); // 50 + 30
      expect(totals['Transport'], 20.0);
      expect(totals.containsKey('Salary'), false); // Only expenses
    });
  });
}
