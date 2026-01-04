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
  final Map<String, TextEditingController> _individualAmountControllers = {};
  bool _isUnequalSplit = false;
  double _calculatedTotal = 0.0;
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

  TextEditingController _getControllerFor(String uid) {
    if (!_individualAmountControllers.containsKey(uid)) {
      _individualAmountControllers[uid] = TextEditingController();
    }
    return _individualAmountControllers[uid]!;
  }

  void _calculateTotalAmount() {
    if (!_isUnequalSplit) return;
    double total = 0.0;
    for (var controller in _individualAmountControllers.values) {
      if (controller.text.isNotEmpty) {
        total += double.tryParse(controller.text) ?? 0.0;
      }
    }
    setState(() {
      _calculatedTotal = total;
    });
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
        (!_isUnequalSplit && _amountController.text.isEmpty) ||
        _selectedParticipantUids.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorFillAllFields)),
      );
      return;
    }

    if (_isUnequalSplit) {
      _calculateTotalAmount();
      if (_calculatedTotal <= 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Toplam tutar 0 olamaz')));
        return;
      }
      // Check if all selected participants have amounts
      for (var uid in _selectedParticipantUids) {
        if (_individualAmountControllers[uid]?.text.isEmpty ?? true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lütfen tüm katılımcı tutarlarını girin'),
            ),
          );
          return;
        }
      }
    }

    setState(() => _isLoading = true);
    try {
      final Map<String, double>? individualAmounts = _isUnequalSplit
          ? _individualAmountControllers.map(
              (key, value) => MapEntry(key, double.parse(value.text)),
            )
          : null;

      final amount = _isUnequalSplit
          ? _calculatedTotal
          : double.parse(_amountController.text);

      final expense = SharedExpenseModel(
        id: const Uuid().v4(),
        title: _titleController.text,
        amount: amount,
        payerUid: _payerUid!,
        payerName: _payerUid == FirebaseAuth.instance.currentUser!.uid
            ? (FirebaseAuth.instance.currentUser!.displayName ?? 'Kullanıcı')
            : _friends.firstWhere((f) => f.uid == _payerUid!).displayName,
        participantUids: _selectedParticipantUids,
        individualAmounts: individualAmounts,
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
            if (!_isUnequalSplit) ...[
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
            ],
            SwitchListTile(
              title: const Text(AppStrings.enterIndividualAmounts),
              value: _isUnequalSplit,
              onChanged: (val) {
                setState(() {
                  _isUnequalSplit = val;
                  if (val) {
                    _amountController.clear();
                    for (var uid in _selectedParticipantUids) {
                      if (!_individualAmountControllers.containsKey(uid)) {
                        _individualAmountControllers[uid] =
                            TextEditingController();
                      }
                    }
                  } else {
                    // Reset individual controllers when disabled
                    _individualAmountControllers.clear();
                    _calculateTotalAmount();
                  }
                });
              },
            ),
            if (_isUnequalSplit) ...[
              const SizedBox(height: 8),
              if (_calculatedTotal > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Toplam: ${AppStrings.formatCurrency(_calculatedTotal)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Text(
              AppStrings.participants,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: _isUnequalSplit
                  ? Row(
                      children: [
                        Text(AppStrings.me),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _getControllerFor(myUid),
                            decoration: const InputDecoration(
                              labelText: 'Tutar',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _calculateTotalAmount(),
                          ),
                        ),
                      ],
                    )
                  : Text(AppStrings.me),
              value: _selectedParticipantUids.contains(myUid),
              onChanged: (val) {
                setState(() {
                  if (val!) {
                    _selectedParticipantUids.add(myUid);
                  } else {
                    _selectedParticipantUids.remove(myUid);
                    if (_isUnequalSplit)
                      _individualAmountControllers.remove(myUid);
                  }
                  _calculateTotalAmount();
                });
              },
            ),
            ..._friends.map(
              (friend) => CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: _isUnequalSplit
                    ? Row(
                        children: [
                          Expanded(child: Text(friend.displayName)),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 120,
                            child: TextField(
                              controller: _getControllerFor(friend.uid),
                              decoration: const InputDecoration(
                                labelText: 'Tutar',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _calculateTotalAmount(),
                            ),
                          ),
                        ],
                      )
                    : Text(friend.displayName),
                value: _selectedParticipantUids.contains(friend.uid),
                onChanged: (val) {
                  setState(() {
                    if (val!) {
                      _selectedParticipantUids.add(friend.uid);
                    } else {
                      _selectedParticipantUids.remove(friend.uid);
                      if (_isUnequalSplit)
                        _individualAmountControllers.remove(friend.uid);
                    }
                    _calculateTotalAmount();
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
