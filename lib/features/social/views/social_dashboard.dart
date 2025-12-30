import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';
import 'package:sync_wallet/features/social/services/friend_service.dart';
import 'package:sync_wallet/features/social/services/shared_expense_service.dart';
import 'package:sync_wallet/features/social/utils/debt_calculator.dart';
import 'package:sync_wallet/features/social/views/add_shared_expense_view.dart';
import 'package:sync_wallet/features/social/views/friends_view.dart';

class SocialDashboard extends StatelessWidget {
  const SocialDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Social Finance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FriendsView()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSharedExpenseView()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<SharedExpenseModel>>(
        stream: context.read<SharedExpenseService>().getExpenses(myUid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final expenses = snapshot.data ?? [];
          final balances = DebtCalculator.calculateDebts(expenses, myUid);

          return Column(
            children: [
              // 1. Debt Balance Section
              if (balances.isEmpty)
                const Card(
                  margin: EdgeInsets.all(16),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text("No debts."),
                  ),
                ),

              if (balances.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: balances.length,
                    itemBuilder: (context, index) {
                      final uid = balances.keys.elementAt(index);
                      final amount = balances[uid]!;

                      return FutureBuilder(
                        future: context.read<FriendService>().getUser(uid),
                        builder: (context, userSnap) {
                          final name = userSnap.data?.displayName ?? 'User';
                          final isPositive = amount > 0;

                          return Card(
                            margin: const EdgeInsets.all(8),
                            color: isPositive
                                ? Colors.green[100]
                                : Colors.red[100],
                            child: Container(
                              width: 150,
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    isPositive ? 'Owes you' : 'You owe',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isPositive
                                          ? Colors.green[900]
                                          : Colors.red[900],
                                    ),
                                  ),
                                  Text(
                                    '₺${amount.abs().toStringAsFixed(1)}',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isPositive
                                          ? Colors.green[900]
                                          : Colors.red[900],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

              const Divider(),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Recent Shared Expenses',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              // 2. Expenses List
              Expanded(
                child: ListView.builder(
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final ex = expenses[index];
                    return ListTile(
                      title: Text(ex.title),
                      subtitle: Text(
                        '${ex.amount}₺ - Paid by ${ex.payerUid == myUid ? 'You' : 'Other'}',
                      ),
                      trailing: Text(ex.date.toString().substring(0, 10)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
