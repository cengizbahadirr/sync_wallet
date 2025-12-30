import 'package:meta/meta.dart';

class TransactionModel {
  final String id;
  final double amount;
  final String category;
  final DateTime date;
  final String? description;
  final String type; // 'income' or 'expense'

  TransactionModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.description,
    required this.type,
  }) : assert(amount > 0, 'Amount must be greater than 0'),
       assert(category.isNotEmpty, 'Category cannot be empty'),
       assert(type == 'income' || type == 'expense', 'Type must be income or expense');

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      type: json['type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'type': type,
    };
  }
}
