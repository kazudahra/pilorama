class Payment {
  final String id;
  final String workerId;
  final double amount;
  final DateTime date;
  final String note;

  Payment({
    required this.id,
    required this.workerId,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'workerId': workerId,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Payment.fromMap(Map<String, dynamic> map) => Payment(
        id: map['id'] as String,
        workerId: map['workerId'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
      );
}
