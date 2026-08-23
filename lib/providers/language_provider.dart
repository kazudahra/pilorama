import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { uz, ru }

class LanguageProvider extends ChangeNotifier {
  static const _prefKey = 'appLanguage';
  AppLanguage _language = AppLanguage.uz;

  AppLanguage get language => _language;

  LanguageProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    _language = saved == 'ru' ? AppLanguage.ru : AppLanguage.uz;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang == AppLanguage.ru ? 'ru' : 'uz');
  }
}
