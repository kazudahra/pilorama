class OrderItem {
  final String id;
  final String terakId; // qaysi terakning materialidan bajarilishi kutilayotgani
  final String materialId;
  final double quantity;
  final String customerName;
  final String phone;
  final String address;
  final DateTime dueDate;
  final bool isCompleted; // yuk jo'natilib, zakaz yopilgan
  final bool notifiedReady; // material yetarli bo'lgani haqida xabar berilganmi
  final bool notifiedDueSoon; // muddat yaqinlashgani haqida xabar berilganmi
  final DateTime createdAt;

  OrderItem({
    required this.id,
    required this.terakId,
    required this.materialId,
    required this.quantity,
    required this.customerName,
    required this.phone,
    this.address = '',
    required this.dueDate,
    this.isCompleted = false,
    this.notifiedReady = false,
    this.notifiedDueSoon = false,
    required this.createdAt,
  });

  OrderItem copyWith({
    bool? isCompleted,
    bool? notifiedReady,
    bool? notifiedDueSoon,
  }) =>
      OrderItem(
        id: id,
        terakId: terakId,
        materialId: materialId,
        quantity: quantity,
        customerName: customerName,
        phone: phone,
        address: address,
        dueDate: dueDate,
        isCompleted: isCompleted ?? this.isCompleted,
        notifiedReady: notifiedReady ?? this.notifiedReady,
        notifiedDueSoon: notifiedDueSoon ?? this.notifiedDueSoon,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'terakId': terakId,
        'materialId': materialId,
        'quantity': quantity,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted ? 1 : 0,
        'notifiedReady': notifiedReady ? 1 : 0,
        'notifiedDueSoon': notifiedDueSoon ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        id: map['id'] as String,
        terakId: map['terakId'] as String? ?? '',
        materialId: map['materialId'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        customerName: map['customerName'] as String,
        phone: map['phone'] as String,
        address: map['address'] as String? ?? '',
        dueDate: DateTime.parse(map['dueDate'] as String),
        isCompleted: (map['isCompleted'] as int) == 1,
        notifiedReady: (map['notifiedReady'] as int) == 1,
        notifiedDueSoon: (map['notifiedDueSoon'] as int) == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
