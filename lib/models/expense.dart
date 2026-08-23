class Expense {
  final String id;
  final String type; // masalan: Transport, Yoqilg'i, Ijara yoki foydalanuvchi kiritgan nom
  final double amount;
  final DateTime date;
  final String note;

  Expense({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
        id: map['id'] as String,
        type: map['type'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
      );
}
