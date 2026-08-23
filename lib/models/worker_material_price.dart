/// Ishchi uchun ma'lum bir materialga MAXSUS ishchi narxi (agar
/// belgilanmagan bo'lsa - shu terakdagi material uchun standart ishchi
/// narxi qo'llanadi). Faqat "ishiga qarab" ishchilar uchun ma'noga ega.
class WorkerMaterialPrice {
  final String workerId;
  final String materialId;
  final double price;

  WorkerMaterialPrice({
    required this.workerId,
    required this.materialId,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
        'workerId': workerId,
        'materialId': materialId,
        'price': price,
      };

  factory WorkerMaterialPrice.fromMap(Map<String, dynamic> map) =>
      WorkerMaterialPrice(
        workerId: map['workerId'] as String,
        materialId: map['materialId'] as String,
        price: (map['price'] as num).toDouble(),
      );
}
