/// Ish turlari ro'yxati (masalan: Sartirofka, Parket yotqizish).
/// Foydalanuvchi "Boshqa" orqali yangi turini qo'shib, ro'yxatga saqlashi mumkin.
class WorkType {
  final String id;
  final String name;

  WorkType({required this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory WorkType.fromMap(Map<String, dynamic> map) =>
      WorkType(id: map['id'] as String, name: map['name'] as String);

  @override
  bool operator ==(Object other) => other is WorkType && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
