class SharedExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String payerUid;
  final List<String> participantUids;
  final DateTime date;
  final bool isSettled;

  SharedExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.payerUid,
    required this.participantUids,
    required this.date,
    this.isSettled = false,
  }) : assert(amount > 0, 'Amount must be greater than 0'),
       assert(title.isNotEmpty, 'Title cannot be empty'),
       assert(participantUids.isNotEmpty, 'At least one participant is required');

  factory SharedExpenseModel.fromJson(Map<String, dynamic> json) {
    return SharedExpenseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      payerUid: json['payerUid'] as String,
      participantUids: List<String>.from(json['participantUids'] as List),
      date: DateTime.parse(json['date'] as String),
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'payerUid': payerUid,
      'participantUids': participantUids,
      'date': date.toIso8601String(),
      'isSettled': isSettled,
    };
  }
}
