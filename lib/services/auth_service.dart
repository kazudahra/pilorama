import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/device_status.dart';

/// Ro'yxatdan o'tish, sinov muddati va bloklanganlikni tekshirish uchun
/// backend bilan ishlaydigan xizmat.
///
/// KUTILAYOTGAN BACKEND KONTRAKTI (agar sizning API boshqacha bo'lsa,
/// shu faylni moslashtirish kifoya - boshqa hech qaysi faylga tegilmaydi):
///
///   POST {baseUrl}/register
///     so'rov:  { "name": "...", "phone": "...", "deviceId": "...", "deviceName": "..." }
///     javob:   { "trialEnd": "2026-01-01T00:00:00Z", "blocked": false }
///
///   GET {baseUrl}/status?deviceId=...
///     javob:   { "trialEnd": "2026-01-01T00:00:00Z", "blocked": false }
class AuthService {
  // O'zingizning to'g'ri Vercel backend havolangizni shu yerga yozing:
  static const String _baseUrl = "https://plaramma-backend.vercel.app/api";

  static const _prefDeviceId = 'deviceId';
  static const _prefRegistered = 'isRegistered';
  static const _prefName = 'regName';
  static const _prefPhone = 'regPhone';
  static const _prefCachedStatus = 'cachedDeviceStatus';

  /// Qurilma uchun barqaror identifikator. Android'da mavjud bo'lsa
  /// qurilmaning o'z ID'sidan foydalanadi, aks holda bir marta generatsiya
  /// qilib SharedPreferences'da saqlaydi (keyingi safarlar bir xil bo'lishi
  /// uchun).
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_prefDeviceId);
    if (cached != null && cached.isNotEmpty) return cached;

    String id = const Uuid().v4();
    try {
      if (Platform.isAndroid) {
        final info = await DeviceInfoPlugin().androidInfo;
        if (info.id.isNotEmpty) id = info.id;
      }
    } catch (_) {
      // olishning imkoni bo'lmasa, generatsiya qilingan UUID qoladi
    }
    await prefs.setString(_prefDeviceId, id);
    return id;
  }

  static Future<String> getDeviceName() async {
    try {
      if (Platform.isAndroid) {
        final info = await DeviceInfoPlugin().androidInfo;
        return '${info.brand} ${info.model}'.trim();
      }
    } catch (_) {}
    return 'Noma\'lum qurilma';
  }

  static Future<bool> isRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefRegistered) ?? false;
  }

  static Future<({String? name, String? phone})> getSavedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return (name: prefs.getString(_prefName), phone: prefs.getString(_prefPhone));
  }

  /// Ismi va telefon raqami bilan ro'yxatdan o'tkazadi. Muvaffaqiyatli
  /// bo'lsa DeviceStatus qaytaradi va uni lokal keshga saqlaydi.
  /// Xatolik bo'lsa (internet yo'q, server javob bermadi) Exception otadi.
  static Future<DeviceStatus> register({required String name, required String phone}) async {
    final deviceId = await getDeviceId();
    final deviceName = await getDeviceName();

    final response = await http
        .post(
          Uri.parse('$_baseUrl/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name,
            'phone': phone,
            'deviceId': deviceId,
            'deviceName': deviceName,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('server_error_${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final status = DeviceStatus.fromJson(json);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefRegistered, true);
    await prefs.setString(_prefName, name);
    await prefs.setString(_prefPhone, phone);
    await _cacheStatus(status);

    return status;
  }

  /// Serverdan joriy holatni (bloklangan/sinov muddati) qayta tekshiradi.
  /// Internet yo'q yoki server javob bermasa - null qaytaradi, chaqiruvchi
  /// tomon shu holda keshdagi (oxirgi bilingan) holatdan foydalanishi kerak.
  static Future<DeviceStatus?> checkStatus() async {
    try {
      final deviceId = await getDeviceId();
      final response = await http
          .get(Uri.parse('$_baseUrl/status?deviceId=$deviceId'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final status = DeviceStatus.fromJson(json);
      await _cacheStatus(status);
      return status;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _cacheStatus(DeviceStatus status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefCachedStatus, jsonEncode(status.toCache()));
  }

  /// Internetga chiqmasdan, eng oxirgi bilingan holatni qaytaradi.
  static Future<DeviceStatus?> getCachedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefCachedStatus);
    if (raw == null) return null;
    try {
      return DeviceStatus.fromCache(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
