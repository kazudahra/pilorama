import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Materiallar miqdorini butun ilova bo'yicha qanday ko'rsatish: donada
/// yoki kubda (m3). Faqat ko'rinishga ta'sir qiladi - bazada miqdor
/// har doim dona (piece) sifatida saqlanadi, kub faqat shundan hisoblanadi.
enum QuantityDisplayMode { piece, cube }

class UnitDisplayProvider extends ChangeNotifier {
  static const _prefKey = 'quantityDisplayMode';
  QuantityDisplayMode _mode = QuantityDisplayMode.piece;

  QuantityDisplayMode get mode => _mode;
  bool get isCubeMode => _mode == QuantityDisplayMode.cube;

  UnitDisplayProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    _mode = saved == 'cube' ? QuantityDisplayMode.cube : QuantityDisplayMode.piece;
    notifyListeners();
  }

  Future<void> setMode(QuantityDisplayMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, mode == QuantityDisplayMode.cube ? 'cube' : 'piece');
  }

  Future<void> toggle() async {
    await setMode(
      _mode == QuantityDisplayMode.piece
          ? QuantityDisplayMode.cube
          : QuantityDisplayMode.piece,
    );
  }
}
