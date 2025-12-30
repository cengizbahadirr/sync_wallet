import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/widgets/auth_button.dart';
import 'package:sync_wallet/features/auth/widgets/auth_text_field.dart';
import 'package:sync_wallet/features/core/constants/app_strings.dart';
import 'package:sync_wallet/features/personal/models/transaction_model.dart';
import 'package:sync_wallet/features/personal/services/transaction_service.dart';
import 'package:uuid/uuid.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = AppStrings.categoryFood;
  String _selectedType = 'expense';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  final List<String> _categories = [
    AppStrings.categoryFood,
    AppStrings.categoryTransport,
    AppStrings.categoryBills,
    AppStrings.categorySalary,
    AppStrings.categoryEntertainment,
    AppStrings.categoryShopping,
    AppStrings.categoryEducation,
    AppStrings.categoryHealth,
    AppStrings.categoryOther,
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveTransaction() async {
    final amountText = _amountController.text;
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorEmptyAmount)),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorInvalidAmount)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final transaction = TransactionModel(
        id: const Uuid().v4(),
        amount: amount,
        category: _selectedCategory,
        date: _selectedDate,
        description: _descriptionController.text,
        type: _selectedType,
      );

      await context.read<TransactionService>().addTransaction(uid, transaction);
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
    final isFormValid = _amountController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addTransaction)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tür Seçimi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(AppStrings.expense),
                  selected: _selectedType == 'expense',
                  onSelected: (selected) =>
                      setState(() => _selectedType = 'expense'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(AppStrings.income),
                  selected: _selectedType == 'income',
                  onSelected: (selected) =>
                      setState(() => _selectedType = 'income'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _amountController,
              label: AppStrings.amountRequired,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: AppStrings.categoryRequired,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                '${AppStrings.date}: ${_selectedDate.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: AppStrings.descriptionOptional,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AuthButton(
              text: AppStrings.saveTransaction,
              onPressed: isFormValid ? _saveTransaction : () {},
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
