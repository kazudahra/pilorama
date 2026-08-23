class Dispatch {
  final String id;
  final String terakId; // qaysi terakning omboridan chiqarilgani
  final String materialId;
  final double quantity;
  final DateTime date;
  final String name; // qabul qiluvchi/mijoz ismi
  final String address;
  final String phone;
  final double unitPrice; // 1 dona/birlik uchun sotish narxi (shu yuk uchun)

  Dispatch({
    required this.id,
    required this.terakId,
    required this.materialId,
    required this.quantity,
    required this.date,
    required this.name,
    required this.address,
    required this.phone,
    this.unitPrice = 0,
  });

  double get totalRevenue => quantity * unitPrice;

  Map<String, dynamic> toMap() => {
        'id': id,
        'terakId': terakId,
        'materialId': materialId,
        'quantity': quantity,
        'date': date.toIso8601String(),
        'name': name,
        'address': address,
        'phone': phone,
        'unitPrice': unitPrice,
      };

  factory Dispatch.fromMap(Map<String, dynamic> map) => Dispatch(
        id: map['id'] as String,
        terakId: map['terakId'] as String? ?? '',
        materialId: map['materialId'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        name: map['name'] as String? ?? '',
        address: map['address'] as String,
        phone: map['phone'] as String,
        unitPrice:
            map['unitPrice'] == null ? 0 : (map['unitPrice'] as num).toDouble(),
      );
}
