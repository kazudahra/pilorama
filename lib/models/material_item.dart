enum PricingMode { perPiece, perRow, perCube }

/// Material turining umumiy katalogi.
///
/// - perPiece (dona): narx 1 dona uchun so'raladi. thicknessCm/widthCm/
///   lengthCm ixtiyoriy - kiritilsa faqat dona<->kub KO'RINISHINI
///   almashtirish uchun ishlatiladi, narxga ta'sir qilmaydi.
/// - perRow (qator): narx 1 qator uchun so'raladi, o'lchamlar yo'q.
/// - perCube (kub metr): narx 1 M³ UCHUN so'raladi (dona uchun emas!).
///   thicknessCm/widthCm/lengthCm MAJBURIY - shulardan 1 dona hajmi
///   hisoblanadi va kiritilgan "1 m3" narxi shu hajmga ko'paytirilib,
///   ichki tizimda 1 donaga teng keladigan narx sifatida saqlanadi -
///   shunday qilib butun ilova (ish haqi, foyda va h.k.) hamon "1 dona"
///   asosida ishlayveradi, faqat narx kiritilishi kub bo'yicha bo'ladi.
class MaterialItem {
  final String id;
  final String name; // masalan: Vassa, Dona, Kvadrat, Bay
  final String unit; // dona, qator, m³
  final PricingMode pricingMode;
  final double? thicknessCm;
  final double? widthCm;
  final double? lengthCm;

  MaterialItem({
    required this.id,
    required this.name,
    required this.unit,
    this.pricingMode = PricingMode.perPiece,
    this.thicknessCm,
    this.widthCm,
    this.lengthCm,
  });

  /// 1 dona taxtaning hajmi (m3). Uchala o'lcham ham kiritilgan bo'lsagina
  /// hisoblanadi.
  double? get pieceVolumeM3 {
    if (thicknessCm == null || widthCm == null || lengthCm == null) {
      return null;
    }
    if (thicknessCm! <= 0 || widthCm! <= 0 || lengthCm! <= 0) return null;
    return (thicknessCm! / 100) * (widthCm! / 100) * (lengthCm! / 100);
  }

  /// Shu material dona <-> kub aylantirishni qo'llab-quvvatlaydimi
  bool get supportsCubeConversion => pieceVolumeM3 != null;

  /// Necha dona -> necha m3
  double? pieceToCube(double pieceCount) {
    final v = pieceVolumeM3;
    if (v == null) return null;
    return pieceCount * v;
  }

  /// Necha m3 -> necha dona
  double? cubeToPiece(double cubeCount) {
    final v = pieceVolumeM3;
    if (v == null || v == 0) return null;
    return cubeCount / v;
  }

  MaterialItem copyWith({
    String? name,
    String? unit,
    PricingMode? pricingMode,
    double? thicknessCm,
    bool clearThicknessCm = false,
    double? widthCm,
    bool clearWidthCm = false,
    double? lengthCm,
    bool clearLengthCm = false,
  }) =>
      MaterialItem(
        id: id,
        name: name ?? this.name,
        unit: unit ?? this.unit,
        pricingMode: pricingMode ?? this.pricingMode,
        thicknessCm:
            clearThicknessCm ? null : (thicknessCm ?? this.thicknessCm),
        widthCm: clearWidthCm ? null : (widthCm ?? this.widthCm),
        lengthCm: clearLengthCm ? null : (lengthCm ?? this.lengthCm),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'unit': unit,
        'pricingMode': pricingMode == PricingMode.perRow
            ? 'perRow'
            : (pricingMode == PricingMode.perCube ? 'perCube' : 'perPiece'),
        'thicknessCm': thicknessCm,
        'widthCm': widthCm,
        'lengthCm': lengthCm,
      };

  factory MaterialItem.fromMap(Map<String, dynamic> map) => MaterialItem(
        id: map['id'] as String,
        name: map['name'] as String,
        unit: map['unit'] as String,
        pricingMode: map['pricingMode'] == 'perRow'
            ? PricingMode.perRow
            : (map['pricingMode'] == 'perCube'
                ? PricingMode.perCube
                : PricingMode.perPiece),
        thicknessCm: map['thicknessCm'] == null
            ? null
            : (map['thicknessCm'] as num).toDouble(),
        widthCm: map['widthCm'] == null
            ? null
            : (map['widthCm'] as num).toDouble(),
        lengthCm: map['lengthCm'] == null
            ? null
            : (map['lengthCm'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) => other is MaterialItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
