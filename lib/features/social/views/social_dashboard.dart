import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/core/constants/app_strings.dart';
import 'package:sync_wallet/features/core/widgets/empty_state_widget.dart';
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.socialFinance),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: AppStrings.friends,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FriendsView()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSharedExpenseView()),
        ),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.split),
      ),
      body: StreamBuilder<List<SharedExpenseModel>>(
        stream: context.read<SharedExpenseService>().getExpenses(myUid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final expenses = snapshot.data ?? [];
          final balances = DebtCalculator.calculateDebts(expenses, myUid);

          if (expenses.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.group_outlined,
              title: AppStrings.noSharedExpensesTitle,
              subtitle: AppStrings.noSharedExpensesSubtitle,
              actionText: AppStrings.addFriend,
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FriendsView()),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (balances.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      AppStrings.balanceSummary,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: balances.length,
                      itemBuilder: (context, index) {
                        final uid = balances.keys.elementAt(index);
                        final amount = balances[uid]!;
                        final isPositive = amount > 0;

                        return FutureBuilder(
                          future: context.read<FriendService>().getUser(uid),
                          builder: (context, userSnap) {
                            final name =
                                userSnap.data?.displayName ?? 'Kullanıcı';

                            return Container(
                              width: 160,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: Card(
                                color: isPositive
                                    ? colorScheme.primaryContainer
                                    : colorScheme.errorContainer,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: isPositive
                                              ? colorScheme.onPrimaryContainer
                                              : colorScheme.onErrorContainer,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isPositive
                                            ? AppStrings.owesYou
                                            : AppStrings.youOwe,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isPositive
                                              ? colorScheme.onPrimaryContainer
                                                    .withAlpha(180)
                                              : colorScheme.onErrorContainer
                                                    .withAlpha(180),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        AppStrings.formatCurrency(amount.abs()),
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: isPositive
                                              ? colorScheme.onPrimaryContainer
                                              : colorScheme.onErrorContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],

                const Divider(height: 32),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    AppStrings.recentSharedExpenses,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: expenses.length > 10 ? 10 : expenses.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final ex = expenses[index];
                    final isPayer = ex.payerUid == myUid;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: ex.isSettled
                              ? colorScheme.surfaceContainerHighest
                              : colorScheme.primaryContainer,
                          child: Icon(
                            ex.isSettled ? Icons.check : Icons.receipt_long,
                            color: ex.isSettled
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onPrimaryContainer,
                          ),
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
                          '${AppStrings.formatCurrency(ex.amount)} • ${isPayer ? AppStrings.youPaid : AppStrings.otherPaid}',
                        ),
                        trailing: Text(
                          ex.date.toString().substring(0, 10),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}
