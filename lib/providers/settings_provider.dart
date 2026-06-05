import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _themeKey    = 'theme_mode';
  static const _localeKey   = 'locale';
  static const _currencyKey = 'currency';

  ThemeMode _themeMode = ThemeMode.light;
  Locale    _locale    = const Locale('es');
  String    _currency  = 'MXN';

  ThemeMode get themeMode => _themeMode;
  Locale    get locale    => _locale;
  String    get currency  => _currency;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString(_themeKey) ?? 'light';
    final lang  = prefs.getString(_localeKey) ?? 'es';
    _currency   = prefs.getString(_currencyKey) ?? 'MXN';

    _themeMode = theme == 'dark'
        ? ThemeMode.dark
        : theme == 'system'
            ? ThemeMode.system
            : ThemeMode.light;
    _locale = Locale(lang);
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _themeKey,
        mode == ThemeMode.dark
            ? 'dark'
            : mode == ThemeMode.system
                ? 'system'
                : 'light');
    notifyListeners();
  }

  Future<void> setLocale(String langCode) async {
    _locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, langCode);
    notifyListeners();
  }

  Future<void> setCurrency(String c) async {
    _currency = c;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, c);
    notifyListeners();
  }
}
