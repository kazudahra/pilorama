import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Taxta o'lchamlari (qalinlik/eni/uzunlik) qaysi birlikda kiritilsin:
/// millimetr, santimetr yoki metr. Bazada har doim santimetrda saqlanadi -
/// bu faqat kiritish/ko'rsatish birligi.
enum DimensionUnit { mm, cm, m }

extension DimensionUnitX on DimensionUnit {
  String get suffix {
    switch (this) {
      case DimensionUnit.mm:
        return 'mm';
      case DimensionUnit.cm:
        return 'sm';
      case DimensionUnit.m:
        return 'm';
    }
  }

  /// Shu birlikdagi 1 dona = necha santimetr
  double get toCmFactor {
    switch (this) {
      case DimensionUnit.mm:
        return 0.1;
      case DimensionUnit.cm:
        return 1;
      case DimensionUnit.m:
        return 100;
    }
  }

  double cmToUnit(double cm) => cm / toCmFactor;
  double unitToCm(double value) => value * toCmFactor;
}

class DimensionUnitProvider extends ChangeNotifier {
  static const _prefKey = 'dimensionUnit';
  DimensionUnit _unit = DimensionUnit.cm;

  DimensionUnit get unit => _unit;

  DimensionUnitProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    _unit = DimensionUnit.values.firstWhere(
      (u) => u.name == saved,
      orElse: () => DimensionUnit.cm,
    );
    notifyListeners();
  }

  Future<void> setUnit(DimensionUnit unit) async {
    _unit = unit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, unit.name);
  }
}
