import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Pul summasi kiritiladigan TextField'lar uchun - foydalanuvchi raqam
/// yozayotganda avtomatik minglik orasiga probel qo'yadi (masalan
/// "100000" -> "100 000"). Faqat butun sonlar bilan ishlaydi (pul
/// summalari uchun kifoya).
class ThousandsInputFormatter extends TextInputFormatter {
  static final _plain = NumberFormat.decimalPattern('uz');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final number = int.parse(digitsOnly);
    final formatted = _plain.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Formatlangan matndan ("100 000") haqiqiy sonni ("100000" -> 100000.0)
  /// qaytaradi.
  static double? parse(String formatted) {
    final digitsOnly = formatted.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return null;
    return double.tryParse(digitsOnly);
  }

  /// TextEditingController'ni boshlang'ich qiymat bilan to'ldirishda
  /// ishlatiladi - "50000" o'rniga "50 000" ko'rinishida ko'rsatadi.
  static String formatInitial(num value) => _plain.format(value.round());
}
