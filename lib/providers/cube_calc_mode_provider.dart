import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ish qo'shishda "Kub" tanlanganda summa qanday hisoblansin:
/// - derived: foydalanuvchi DONA sonini kiritadi, tizim taxta o'lchamidan
///   (1 dona hajmi) kelib chiqib avtomatik m3ga aylantiradi va shundan
///   hisoblaydi (masalan 1 dona = 0.008 m3 bo'lsa, kub narxining 0.8%i).
/// - direct: foydalanuvchi to'g'ridan-to'g'ri necha M3 ekanini kiritadi,
///   hech qanday aylantirishsiz shu son x kub narxi.
enum CubeCalcMode { derived, direct }

class CubeCalcModeProvider extends ChangeNotifier {
  static const _prefKey = 'cubeCalcMode';
  CubeCalcMode _mode = CubeCalcMode.direct;

  CubeCalcMode get mode => _mode;
  bool get isDirect => _mode == CubeCalcMode.direct;

  CubeCalcModeProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    _mode = saved == 'derived' ? CubeCalcMode.derived : CubeCalcMode.direct;
    notifyListeners();
  }

  Future<void> setMode(CubeCalcMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, mode == CubeCalcMode.derived ? 'derived' : 'direct');
  }
}
