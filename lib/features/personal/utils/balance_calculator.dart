import 'package:sync_wallet/features/personal/models/transaction_model.dart';

class BalanceCalculator {
  static double calculateNetBalance(List<TransactionModel> transactions) {
    double income = 0;
    double expense = 0;

    for (var tx in transactions) {
      if (tx.type == 'income') {
        income += tx.amount;
      } else if (tx.type == 'expense') {
        expense += tx.amount;
      }
    }
    return income - expense;
  }

  static double calculateTotalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((tx) => tx.type == 'income')
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  static double calculateTotalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((tx) => tx.type == 'expense')
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  static Map<String, double> calculateCategoryTotals(
    List<TransactionModel> transactions,
  ) {
    final Map<String, double> totals = {};
    for (var tx in transactions) {
      if (tx.type == 'expense') {
        totals[tx.category] = (totals[tx.category] ?? 0) + tx.amount;
      }
    }
    return totals;
  }
}
