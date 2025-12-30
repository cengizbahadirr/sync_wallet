import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:sync_wallet/features/core/constants/app_strings.dart';
import 'package:sync_wallet/features/social/models/shared_expense_model.dart';
import 'package:sync_wallet/features/social/services/friend_service.dart';
import 'package:sync_wallet/features/social/services/shared_expense_service.dart';
import 'package:uuid/uuid.dart';

class AddSharedExpenseView extends StatefulWidget {
  const AddSharedExpenseView({super.key});

  @override
  State<AddSharedExpenseView> createState() => _AddSharedExpenseViewState();
}

class _AddSharedExpenseViewState extends State<AddSharedExpenseView> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final List<String> _selectedParticipantUids = [];
  String? _payerUid;
  List<UserModel> _friends = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
    _payerUid = FirebaseAuth.instance.currentUser!.uid;
    _selectedParticipantUids.add(_payerUid!);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _loadFriends() async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final friends = await context.read<FriendService>().getFriends(myUid);
    if (mounted) {
      setState(() {
        _friends = friends;
      });
    }
  }

  void _saveExpense() async {
    if (_titleController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _selectedParticipantUids.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorFillAllFields)),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final expense = SharedExpenseModel(
        id: const Uuid().v4(),
        title: _titleController.text,
        amount: double.parse(_amountController.text),
        payerUid: _payerUid!,
        participantUids: _selectedParticipantUids,
        date: DateTime.now(),
      );

      await context.read<SharedExpenseService>().createExpense(expense);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppStrings.errorOccurred}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addSharedExpense)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: AppStrings.title,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: AppStrings.amount,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.participants,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            CheckboxListTile(
              title: Text(AppStrings.me),
              value: _selectedParticipantUids.contains(myUid),
              onChanged: (val) {
                setState(() {
                  if (val!) {
                    _selectedParticipantUids.add(myUid);
                  } else {
                    _selectedParticipantUids.remove(myUid);
                  }
                });
              },
            ),
            ..._friends.map(
              (friend) => CheckboxListTile(
                title: Text(friend.displayName),
                value: _selectedParticipantUids.contains(friend.uid),
                onChanged: (val) {
                  setState(() {
                    if (val!) {
                      _selectedParticipantUids.add(friend.uid);
                    } else {
                      _selectedParticipantUids.remove(friend.uid);
                    }
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.payer,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            DropdownButton<String>(
              value: _payerUid,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: myUid, child: Text(AppStrings.me)),
                ..._friends.map(
                  (f) => DropdownMenuItem(
                    value: f.uid,
                    child: Text(f.displayName),
                  ),
                ),
              ],
              onChanged: (val) => setState(() => _payerUid = val),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _saveExpense,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.saveExpense),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
