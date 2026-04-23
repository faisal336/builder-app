import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class LocaleService extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isUrdu => _locale.languageCode == 'ur';
  String get languageCode => _locale.languageCode;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(AppConfig.localeKey) ?? 'en';
    _locale = Locale(code);
  }

  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.localeKey, languageCode);
    notifyListeners();
  }

  Future<void> toggleLocale() async {
    final newCode = _locale.languageCode == 'en' ? 'ur' : 'en';
    await setLocale(newCode);
  }

  /// Get translated text — returns Urdu variant if available and locale is Urdu.
  String tr(String? en, String? ur) {
    if (isUrdu && ur != null && ur.isNotEmpty) return ur;
    return en ?? '';
  }
}
