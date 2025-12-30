import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';
import 'package:sync_wallet/features/social/services/shared_expense_service.dart';
import 'package:sync_wallet/features/social/utils/debt_calculator.dart';

class FriendDetailView extends StatefulWidget {
  final UserModel friend;

  const FriendDetailView({super.key, required this.friend});

  @override
  State<FriendDetailView> createState() => _FriendDetailViewState();
}

class _FriendDetailViewState extends State<FriendDetailView> {
  void _settleDebt() async {
    try {
      final myUid = FirebaseAuth.instance.currentUser!.uid;
      await context.read<SharedExpenseService>().settleDebt(
        myUid,
        widget.friend.uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Debt settled!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.friend.displayName)),
      body: StreamBuilder<List<SharedExpenseModel>>(
        stream: context.read<SharedExpenseService>().getExpenses(myUid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allExpenses = snapshot.data!;
          final mutualExpenses = allExpenses
              .where((e) => e.participantUids.contains(widget.friend.uid))
              .toList();
          final balances = DebtCalculator.calculateDebts(allExpenses, myUid);
          final balance = balances[widget.friend.uid] ?? 0.0;
          final isPositive = balance > 0;

          return Column(
            children: [
              // Balance Card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: balance == 0
                      ? Colors.grey[200]
                      : (isPositive ? Colors.green[100] : Colors.red[100]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      balance == 0
                          ? 'All settled up!'
                          : (isPositive
                                ? '${widget.friend.displayName} owes you'
                                : 'You owe ${widget.friend.displayName}'),
                      style: TextStyle(
                        fontSize: 16,
                        color: balance == 0
                            ? Colors.black54
                            : (isPositive
                                  ? Colors.green[900]
                                  : Colors.red[900]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      balance == 0
                          ? '₺0.00'
                          : '₺${balance.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: balance == 0
                            ? Colors.black87
                            : (isPositive
                                  ? Colors.green[900]
                                  : Colors.red[900]),
                      ),
                    ),
                  ],
                ),
              ),

              // Action Buttons
              if (balance != 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _settleDebt,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPositive
                                ? Colors.green
                                : Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            isPositive ? 'Payment Received' : 'Payment Made',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const Divider(),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'History with this friend',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              // History List
              Expanded(
                child: ListView.builder(
                  itemCount: mutualExpenses.length,
                  itemBuilder: (context, index) {
                    final ex = mutualExpenses[index];
                    final isPayer = ex.payerUid == myUid;
                    return ListTile(
                      leading: Icon(
                        ex.isSettled ? Icons.check_circle : Icons.money_off,
                        color: ex.isSettled ? Colors.green : Colors.grey,
                      ),
                      title: Text(
                        ex.title,
                        style: TextStyle(
                          decoration: ex.isSettled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        '${ex.amount}₺ • ${isPayer ? "You paid" : "${widget.friend.displayName} paid"}',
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
