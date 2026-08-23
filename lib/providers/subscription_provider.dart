import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// DEMO obuna holati - hozircha hech qanday haqiqiy to'lov yoki backend
/// ulanmagan. Click Business shartnomasi va API kalitlari tayyor bo'lgach,
/// `activateSubscription()` o'rniga haqiqiy backend/Click chaqiruvi
/// qo'yiladi (bu yerda TODO bilan belgilangan).
///
/// XAVFSIZLIK: karta raqami TO'LIQ hech qachon saqlanmaydi - faqat oxirgi
/// 4 raqami va ega ismi (faqat ko'rsatish uchun). Haqiqiy integratsiyada
/// karta ma'lumoti to'g'ridan-to'g'ri Click serveriga boradi, bizning
/// tomonimizda faqat ular qaytargan token saqlanadi.
class SubscriptionProvider extends ChangeNotifier {
  static const _expiresKey = 'subscriptionExpiresAt';
  static const _cardLast4Key = 'savedCardLast4';
  static const _cardHolderKey = 'savedCardHolder';

  DateTime? _expiresAt;
  String? _cardLast4;
  String? _cardHolder;
  bool _loaded = false;

  DateTime? get expiresAt => _expiresAt;
  String? get cardLast4 => _cardLast4;
  String? get cardHolder => _cardHolder;
  bool get hasSavedCard => _cardLast4 != null;
  bool get loaded => _loaded;

  bool get isActive =>
      _expiresAt != null && _expiresAt!.isAfter(DateTime.now());

  Duration get remaining {
    if (_expiresAt == null) return Duration.zero;
    final d = _expiresAt!.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  SubscriptionProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final expiresIso = prefs.getString(_expiresKey);
    _expiresAt = expiresIso != null ? DateTime.tryParse(expiresIso) : null;
    _cardLast4 = prefs.getString(_cardLast4Key);
    _cardHolder = prefs.getString(_cardHolderKey);
    _loaded = true;
    notifyListeners();
  }

  /// Kartani saqlaydi - FAQAT oxirgi 4 raqam va ega ismi, ko'rsatish uchun.
  /// To'liq raqam bu metodga umuman berilmaydi (chaqiruvchi tomon shuni
  /// kesib beradi).
  Future<void> saveCard({required String last4, required String holder}) async {
    _cardLast4 = last4;
    _cardHolder = holder;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cardLast4Key, last4);
    await prefs.setString(_cardHolderKey, holder);
  }

  Future<void> removeCard() async {
    _cardLast4 = null;
    _cardHolder = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cardLast4Key);
    await prefs.remove(_cardHolderKey);
  }

  /// DEMO: 1 oylik obunani faollashtiradi (mahalliy, to'lovsiz).
  /// TODO(click-backend): bu yerda backendga so'rov yuborilib, Click orqali
  /// saqlangan karta (token) bilan haqiqiy to'lov amalga oshiriladi, va
  /// backend tasdiqlagach shu metod (yoki muqobili) chaqiriladi.
  Future<void> activateSubscription({int days = 30}) async {
    _expiresAt = DateTime.now().add(Duration(days: days));
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_expiresKey, _expiresAt!.toIso8601String());
  }
}
