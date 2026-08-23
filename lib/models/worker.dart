/// Ishchi qanday to'lanadi: ishiga qarab (dona/qator asosida hisoblanadi)
/// yoki belgilangan maosh (kunlik/haftalik/oylik - material ishiga bog'liq
/// emas).
enum WorkerSalaryType { piecework, daily, weekly, monthly }

class Worker {
  final String id;
  final String name;
  final String phone;
  final DateTime createdAt;
  final WorkerSalaryType salaryType;
  final double? fixedWageAmount; // kunlik/haftalik/oylik summasi (agar bor bo'lsa)

  Worker({
    required this.id,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.salaryType = WorkerSalaryType.piecework,
    this.fixedWageAmount,
  });

  /// Ishiga qarab (material asosida) hisoblanadigan ishchimi
  bool get isPiecework => salaryType == WorkerSalaryType.piecework;

  Worker copyWith({
    String? name,
    String? phone,
    WorkerSalaryType? salaryType,
    double? fixedWageAmount,
    bool clearFixedWageAmount = false,
  }) =>
      Worker(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        createdAt: createdAt,
        salaryType: salaryType ?? this.salaryType,
        fixedWageAmount: clearFixedWageAmount
            ? null
            : (fixedWageAmount ?? this.fixedWageAmount),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'createdAt': createdAt.toIso8601String(),
        'salaryType': salaryType.name,
        'fixedWageAmount': fixedWageAmount,
      };

  factory Worker.fromMap(Map<String, dynamic> map) => Worker(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        salaryType: WorkerSalaryType.values.firstWhere(
          (v) => v.name == map['salaryType'],
          orElse: () => WorkerSalaryType.piecework,
        ),
        fixedWageAmount: map['fixedWageAmount'] == null
            ? null
            : (map['fixedWageAmount'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) => other is Worker && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
