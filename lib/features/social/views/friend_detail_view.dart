import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:sync_wallet/features/core/constants/app_strings.dart';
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
      ).showSnackBar(const SnackBar(content: Text(AppStrings.debtSettled)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppStrings.errorOccurred}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final colorScheme = Theme.of(context).colorScheme;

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
              // Bakiye Kartı
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: balance == 0
                      ? colorScheme.surfaceContainerHighest
                      : (isPositive
                            ? colorScheme.primaryContainer
                            : colorScheme.errorContainer),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      balance == 0
                          ? AppStrings.allSettledUp
                          : (isPositive
                                ? '${widget.friend.displayName} ${AppStrings.owesYou}'
                                : '${widget.friend.displayName}\'a ${AppStrings.youOwe}'),
                      style: TextStyle(
                        fontSize: 16,
                        color: balance == 0
                            ? colorScheme.onSurfaceVariant
                            : (isPositive
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onErrorContainer),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.formatCurrency(balance.abs()),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: balance == 0
                            ? colorScheme.onSurface
                            : (isPositive
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),

              // Aksiyon Butonları
              if (balance != 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _settleDebt,
                      icon: Icon(
                        isPositive ? Icons.check_circle : Icons.payment,
                      ),
                      label: Text(
                        isPositive
                            ? AppStrings.paymentReceived
                            : AppStrings.paymentMade,
                      ),
                    ),
                  ),
                ),

              const Divider(height: 32),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppStrings.historyWithFriend,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Geçmiş Listesi
              Expanded(
                child: ListView.builder(
                  itemCount: mutualExpenses.length,
                  itemBuilder: (context, index) {
                    final ex = mutualExpenses[index];
                    final isPayer = ex.payerUid == myUid;
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: Icon(
                          ex.isSettled ? Icons.check_circle : Icons.money_off,
                          color: ex.isSettled
                              ? Colors.green
                              : colorScheme.onSurfaceVariant,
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
                          '${AppStrings.formatCurrency(ex.amount)} • ${isPayer ? AppStrings.youPaid : "${widget.friend.displayName} ödedi"}',
                        ),
                        trailing: Text(ex.date.toString().substring(0, 10)),
                      ),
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
