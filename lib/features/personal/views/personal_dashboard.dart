import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/core/widgets/empty_state_widget.dart';
import 'package:sync_wallet/features/core/widgets/gradient_balance_card.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';
import 'package:sync_wallet/features/personal/services/transaction_service.dart';
import 'package:sync_wallet/features/personal/utils/balance_calculator.dart';
import 'package:sync_wallet/features/personal/views/add_transaction_view.dart';
import 'package:sync_wallet/features/personal/widgets/expense_pie_chart.dart';
import 'package:sync_wallet/features/personal/widgets/transaction_list_token.dart';

class PersonalDashboard extends StatelessWidget {
  const PersonalDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not signed in')));
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: 'app_logo',
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Personal Finance'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionView()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: context.read<TransactionService>().getTransactions(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data ?? [];

          if (transactions.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'No Transactions Yet',
              subtitle:
                  'Start tracking your finances by adding your first transaction.',
              actionText: 'Add Transaction',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionView()),
              ),
            );
          }

          final netBalance = BalanceCalculator.calculateNetBalance(
            transactions,
          );
          final categoryTotals = BalanceCalculator.calculateCategoryTotals(
            transactions,
          );

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Balance Card
                GradientBalanceCard(
                  title: 'Net Balance',
                  amount: '₺${netBalance.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet,
                  isPositive: netBalance >= 0,
                ),

                // Pie Chart Section
                if (categoryTotals.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Expense Breakdown',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 220,
                    child: ExpensePieChart(categoryTotals: categoryTotals),
                  ),
                ],

                // Recent Transactions
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${transactions.length} items',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // Transaction List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: transactions.length > 10
                      ? 10
                      : transactions.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return Card(
                      child: TransactionListToken(
                        transaction: transactions[index],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 80), // FAB space
              ],
            ),
          );
        },
      ),
    );
  }
}
