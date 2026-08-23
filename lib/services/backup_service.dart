import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../db/database_helper.dart';

/// Ma'lumotlar bazasidagi barcha jadvallarni JSON fayl sifatida
/// eksport/import qilish - ilova o'chib ketsa yoki telefon almashsa,
/// ma'lumotlarni tiklash uchun.
class BackupService {
  static const _tables = [
    'workers',
    'work_entries',
    'payments',
    'materials',
    'dispatches',
    'orders',
    'expenses',
  ];

  /// Barcha jadvallarni JSON faylga yozadi va ulashish oynasini ochadi
  /// (Google Drive, Telegram va h.k.ga saqlash mumkin bo'ladi).
  static Future<void> exportBackup() async {
    final db = DatabaseHelper.instance;
    final Map<String, dynamic> data = {};
    for (final table in _tables) {
      data[table] = await db.getAll(table);
    }
    data['exportedAt'] = DateTime.now().toIso8601String();

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'parket_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonEncode(data));

    await Share.shareXFiles([XFile(file.path)],
        text: "Parket Boshqaruv - zaxira nusxa");
  }

  /// Foydalanuvchi tanlagan JSON fayldan barcha jadvallarni tiklaydi.
  /// Muvaffaqiyatli bo'lsa true qaytaradi.
  static Future<bool> importBackup() async {
    // ✅ TO'G'RILANDI: FilePicker.platform.pickFiles chaqirildi
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final Map<String, dynamic> data = jsonDecode(content);

    final db = await DatabaseHelper.instance.database;
    await db.transaction((txn) async {
      for (final table in _tables) {
        if (data[table] == null) continue;
        await txn.delete(table);
        for (final row in (data[table] as List)) {
          await txn.insert(table, Map<String, dynamic>.from(row));
        }
      }
    });
    return true;
  }
}
