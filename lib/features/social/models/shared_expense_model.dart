class SharedExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String payerUid;
  final String? payerName;
  final List<String> participantUids;
  final Map<String, double>? individualAmounts;
  final DateTime date;
  final bool isSettled;

  SharedExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.payerUid,
    this.payerName,
    required this.participantUids,
    this.individualAmounts,
    required this.date,
    this.isSettled = false,
  }) : assert(amount > 0, 'Amount must be greater than 0'),
       assert(title.isNotEmpty, 'Title cannot be empty'),
       assert(
         participantUids.isNotEmpty,
         'At least one participant is required',
       );

  factory SharedExpenseModel.fromJson(Map<String, dynamic> json) {
    return SharedExpenseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      payerUid: json['payerUid'] as String,
      payerName: json['payerName'] as String?,
      participantUids: List<String>.from(json['participantUids'] as List),
      individualAmounts: (json['individualAmounts'] as Map<String, dynamic>?)
          ?.map((k, v) => MapEntry(k, (v as num).toDouble())),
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
      'payerName': payerName,
      'participantUids': participantUids,
      'individualAmounts': individualAmounts,
      'date': date.toIso8601String(),
      'isSettled': isSettled,
    };
  }
}
