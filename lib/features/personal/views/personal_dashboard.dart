import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/services/auth_service.dart';
import 'package:sync_wallet/features/auth/views/login_view.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';
import 'package:sync_wallet/features/personal/services/transaction_service.dart';
import 'package:sync_wallet/features/personal/utils/balance_calculator.dart';
import 'package:sync_wallet/features/personal/views/add_transaction_view.dart';
import 'package:sync_wallet/features/personal/widgets/balance_card.dart';
import 'package:sync_wallet/features/personal/widgets/expense_pie_chart.dart';
import 'package:sync_wallet/features/personal/widgets/transaction_list_token.dart';

class PersonalDashboard extends StatelessWidget {
  const PersonalDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginView();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthService>().signOut();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionView()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: context.read<TransactionService>().getTransactions(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final transactions = snapshot.data ?? [];
          final netBalance = BalanceCalculator.calculateNetBalance(
            transactions,
          );
          final categoryTotals = BalanceCalculator.calculateCategoryTotals(
            transactions,
          );
          final recentTransactions = transactions.take(10).toList();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              BalanceCard(balance: netBalance),
              const SizedBox(height: 24),
              const Text(
                'Harcama Dağılımı',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ExpensePieChart(categoryTotals: categoryTotals),
              const SizedBox(height: 24),
              const Text(
                'Son İşlemler',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (recentTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('Henüz işlem yok')),
                )
              else
                ...recentTransactions.map(
                  (tx) => TransactionListToken(transaction: tx),
                ),
            ],
          );
        },
      ),
    );
  }
}
