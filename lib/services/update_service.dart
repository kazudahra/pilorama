import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// Serverdagi version.json fayldan olingan ma'lumot.
/// Kutilgan JSON namunasi:
/// {
///   "version": "1.0.1",
///   "url": "https://github.com/.../app-release.apk",
///   "notes": "Nimalar o'zgardi (ixtiyoriy)"
/// }
class AppUpdateInfo {
  final String version;
  final String url;
  final String notes;

  AppUpdateInfo({required this.version, required this.url, this.notes = ''});

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) => AppUpdateInfo(
        version: (json['version'] ?? json['latest_version'] ?? '').toString(),
        url: (json['url'] ?? json['apk_url'] ?? json['download_url'] ?? '').toString(),
        notes: (json['notes'] ?? json['changelog'] ?? '').toString(),
      );
}

class UpdateService {
  // Server tomonidan e'lon qilingan versiya faylining manzili.
  static const String _jsonUrl =
      'https://github.com/kazudahra/Plaramma/releases/latest/download/version.json';

  /// Serverdan versiya faylini o'qiydi va joriy ilova versiyasi bilan
  /// solishtiradi. Agar serverdagi versiya yangiroq bo'lsa, AppUpdateInfo
  /// qaytaradi; aks holda yoki xatolik bo'lsa null qaytaradi (ilova ishlashda
  /// davom etadi - yangilanish tekshiruvi hech qachon foydalanuvchini
  /// bloklamasligi kerak).
  static Future<AppUpdateInfo?> checkForUpdate() async {
    try {
      final response = await http
          .get(Uri.parse(_jsonUrl))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final info = AppUpdateInfo.fromJson(data);
      if (info.version.isEmpty || info.url.isEmpty) return null;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      if (_isNewer(info.version, currentVersion)) {
        return info;
      }
      return null;
    } catch (_) {
      // Internet yo'q yoki server javob bermadi - jim o'tkazib yuboramiz.
      return null;
    }
  }

  /// "1.10.2" kabi versiya satrlarini solishtiradi.
  /// remote > local bo'lsa true qaytaradi.
  static bool _isNewer(String remote, String local) {
    final r = _parseVersion(remote);
    final l = _parseVersion(local);
    final len = r.length > l.length ? r.length : l.length;
    for (var i = 0; i < len; i++) {
      final rv = i < r.length ? r[i] : 0;
      final lv = i < l.length ? l[i] : 0;
      if (rv != lv) return rv > lv;
    }
    return false;
  }

  static List<int> _parseVersion(String version) {
    final cleaned = version.split('+').first; // "1.0.1+3" -> "1.0.1"
    return cleaned
        .split('.')
        .map((p) => int.tryParse(p.trim()) ?? 0)
        .toList();
  }

  /// APK faylini ilova ichida (tashqi brauzer ochmasdan) yuklab oladi.
  /// `onProgress` 0.0 dan 1.0 gacha bo'lgan qiymatni qaytaradi (server
  /// fayl hajmini bermasa - null yuboradi, chaqiruvchi tomon "aniqmas"
  /// progress ko'rsatishi kerak). Yuklangan faylning to'liq yo'lini
  /// qaytaradi.
  static Future<String> downloadApk(
    String url, {
    required void Function(double? progress) onProgress,
  }) async {
    final request = http.Request('GET', Uri.parse(url));
    final response = await http.Client().send(request).timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('download_failed_${response.statusCode}');
    }

    final total = response.contentLength;
    var received = 0;

    final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/plaramma_update.apk';
    final file = File(filePath);
    final sink = file.openWrite();

    await response.stream.map((chunk) {
      received += chunk.length;
      if (total != null && total > 0) {
        onProgress(received / total);
      } else {
        onProgress(null);
      }
      return chunk;
    }).pipe(sink);

    await sink.close();
    return filePath;
  }
}
