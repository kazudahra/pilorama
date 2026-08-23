class Terak {
  final String id;
  final String name; // masalan: "Terak 1" yoki foydalanuvchi bergan nom
  final DateTime purchaseDate;
  final double purchasePrice; // teракni sotib olish narxi
  final double resCount; // undan chiqqan "res" soni
  final String note;
  final DateTime createdAt;

  Terak({
    required this.id,
    required this.name,
    required this.purchaseDate,
    required this.purchasePrice,
    this.resCount = 0,
    this.note = '',
    required this.createdAt,
  });

  Terak copyWith({
    String? name,
    double? resCount,
    double? purchasePrice,
    DateTime? purchaseDate,
  }) =>
      Terak(
        id: id,
        name: name ?? this.name,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        purchasePrice: purchasePrice ?? this.purchasePrice,
        resCount: resCount ?? this.resCount,
        note: note,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'purchaseDate': purchaseDate.toIso8601String(),
        'purchasePrice': purchasePrice,
        'resCount': resCount,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Terak.fromMap(Map<String, dynamic> map) => Terak(
        id: map['id'] as String,
        name: map['name'] as String,
        purchaseDate: DateTime.parse(map['purchaseDate'] as String),
        purchasePrice: (map['purchasePrice'] as num).toDouble(),
        resCount: (map['resCount'] as num?)?.toDouble() ?? 0,
        note: map['note'] as String? ?? '',
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  @override
  bool operator ==(Object other) => other is Terak && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
