/// Bitta terak ichidagi bitta material turining joriy miqdori VA shu terak
/// uchun alohida narxlari (ishchi narxi, sotish narxi). Har bir terakning
/// narxlari mustaqil - boshqa terak bilan aralashmaydi.
///
/// Endi bitta material HAM dona, HAM kub narxiga ega bo'lishi mumkin -
/// ikkalasi ham mustaqil, bir-biridan hosila emas. Ish qo'shishda qaysi
/// birlik tanlansa, o'sha narx ishlatiladi.
class TerakMaterialStock {
  final String id;
  final String terakId;
  final String materialId;
  final double quantity;
  final double workerPrice; // 1 dona (yoki 1 qator) uchun ishchi narxi
  final double? sellingPrice; // 1 dona uchun mijozga sotish narxi
  final double? cubeWorkerPrice; // 1 m3 uchun ishchi narxi
  final double? cubePrice; // 1 m3 uchun mijozga sotish narxi
  final double? goal;

  TerakMaterialStock({
    required this.id,
    required this.terakId,
    required this.materialId,
    required this.quantity,
    this.workerPrice = 0,
    this.sellingPrice,
    this.cubeWorkerPrice,
    this.cubePrice,
    this.goal,
  });

  TerakMaterialStock copyWith({
    double? quantity,
    double? workerPrice,
    double? sellingPrice,
    bool clearSellingPrice = false,
    double? cubeWorkerPrice,
    bool clearCubeWorkerPrice = false,
    double? cubePrice,
    bool clearCubePrice = false,
    double? goal,
    bool clearGoal = false,
  }) =>
      TerakMaterialStock(
        id: id,
        terakId: terakId,
        materialId: materialId,
        quantity: quantity ?? this.quantity,
        workerPrice: workerPrice ?? this.workerPrice,
        sellingPrice: clearSellingPrice ? null : (sellingPrice ?? this.sellingPrice),
        cubeWorkerPrice: clearCubeWorkerPrice
            ? null
            : (cubeWorkerPrice ?? this.cubeWorkerPrice),
        cubePrice: clearCubePrice ? null : (cubePrice ?? this.cubePrice),
        goal: clearGoal ? null : (goal ?? this.goal),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'terakId': terakId,
        'materialId': materialId,
        'quantity': quantity,
        'workerPrice': workerPrice,
        'sellingPrice': sellingPrice,
        'cubeWorkerPrice': cubeWorkerPrice,
        'cubePrice': cubePrice,
        'goal': goal,
      };

  factory TerakMaterialStock.fromMap(Map<String, dynamic> map) => TerakMaterialStock(
        id: map['id'] as String,
        terakId: map['terakId'] as String,
        materialId: map['materialId'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        workerPrice:
            map['workerPrice'] == null ? 0 : (map['workerPrice'] as num).toDouble(),
        sellingPrice: map['sellingPrice'] == null
            ? null
            : (map['sellingPrice'] as num).toDouble(),
        cubeWorkerPrice: map['cubeWorkerPrice'] == null
            ? null
            : (map['cubeWorkerPrice'] as num).toDouble(),
        cubePrice: map['cubePrice'] == null
            ? null
            : (map['cubePrice'] as num).toDouble(),
        goal: map['goal'] == null ? null : (map['goal'] as num).toDouble(),
      );
}
