// lib/models/user_expense.dart
class UserExpense {
  int? id;
  String name;
  double amount;
  String category;
  DateTime date;

  UserExpense({
    this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.date,
  });

  factory UserExpense.fromJson(Map<String, dynamic> json) {
    return UserExpense(
      id: json['id'] == null ? null : (json['id'] as num).toInt(),
      name: json['name'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] ?? 'Other',
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }
}
