class WorkEntry {
  final String id;
  final String workerId;
  final String workType; // masalan: "Sartirofka", "Parket yotqizish"
  final double amount; // ish uchun to'lanadigan summa (so'm)
  final DateTime date;
  final String? materialId; // agar shu ish orqali material chiqarilgan bo'lsa
  final double? materialQty; // omborga qo'shiladigan jami miqdor
  final double? rows; // material qatorlab hisoblansa - nechta qator (audit uchun)
  final String? terakId; // material qaysi terakdan chiqqani (ixtiyoriy)
  final bool isGroupWork; // guruh ishi (masalan, res-terak kesish) natijasida yaratilgan yozuvmi
  final String note;

  WorkEntry({
    required this.id,
    required this.workerId,
    required this.workType,
    required this.amount,
    required this.date,
    this.materialId,
    this.materialQty,
    this.rows,
    this.terakId,
    this.isGroupWork = false,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'workerId': workerId,
        'workType': workType,
        'amount': amount,
        'date': date.toIso8601String(),
        'materialId': materialId,
        'materialQty': materialQty,
        'rows': rows,
        'terakId': terakId,
        'isGroupWork': isGroupWork ? 1 : 0,
        'note': note,
      };

  factory WorkEntry.fromMap(Map<String, dynamic> map) => WorkEntry(
        id: map['id'] as String,
        workerId: map['workerId'] as String,
        workType: map['workType'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        materialId: map['materialId'] as String?,
        materialQty: map['materialQty'] == null
            ? null
            : (map['materialQty'] as num).toDouble(),
        rows: map['rows'] == null ? null : (map['rows'] as num).toDouble(),
        terakId: map['terakId'] as String?,
        isGroupWork: (map['isGroupWork'] as int? ?? 0) == 1,
        note: map['note'] as String? ?? '',
      );
}
