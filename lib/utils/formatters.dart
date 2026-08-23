import 'package:intl/intl.dart';
import '../models/material_item.dart';
import '../providers/unit_display_provider.dart';

class Formatters {
  static final _money = NumberFormat.decimalPattern('uz');
  static final _date = DateFormat('dd.MM.yyyy');
  static final _dateTime = DateFormat('dd.MM.yyyy HH:mm');

  static String money(double value) {
    final sign = value < 0 ? '-' : '';
    return "$sign${_money.format(value.abs())} so'm";
  }

  static String number(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return _money.format(value);
  }

  static String date(DateTime date) => _date.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  /// Berilgan material va dona miqdoridan, joriy ko'rish rejimiga (dona/kub)
  /// mos matn qaytaradi. Material kubga aylanmasa (o'lchamlari yo'q bo'lsa),
  /// rejimdan qat'i nazar doim donada ko'rsatiladi.
  static String quantity(
    MaterialItem? material,
    double pieceQty,
    QuantityDisplayMode mode,
  ) {
    if (mode == QuantityDisplayMode.cube &&
        material != null &&
        material.supportsCubeConversion) {
      final cube = material.pieceToCube(pieceQty)!;
      return "${_money.format(cube)} m³";
    }
    final unit = material?.unit ?? 'dona';
    return "${number(pieceQty)} $unit";
  }
}
