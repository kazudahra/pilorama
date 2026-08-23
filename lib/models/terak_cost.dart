class TerakCost {
  final String id;
  final String terakId;
  final String type; // masalan: Tashish (transport), Res olib kelish, Boshqa
  final double amount;
  final DateTime date;
  final String note;
  final double? reysCount; // "Res olib kelish" turi uchun - reys soni
  final double? pricePerReys; // "Res olib kelish" turi uchun - 1 reys narxi

  TerakCost({
    required this.id,
    required this.terakId,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
    this.reysCount,
    this.pricePerReys,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'terakId': terakId,
        'type': type,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'reysCount': reysCount,
        'pricePerReys': pricePerReys,
      };

  factory TerakCost.fromMap(Map<String, dynamic> map) => TerakCost(
        id: map['id'] as String,
        terakId: map['terakId'] as String,
        type: map['type'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
        reysCount: map['reysCount'] == null ? null : (map['reysCount'] as num).toDouble(),
        pricePerReys:
            map['pricePerReys'] == null ? null : (map['pricePerReys'] as num).toDouble(),
      );
}
