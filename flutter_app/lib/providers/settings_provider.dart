import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class SettingsProvider with ChangeNotifier {
  static const String _keyBaseUrl = 'setting_base_url';
  static const String _keyThemeMode = 'setting_theme_mode';
  static const String _keyLanguage = 'setting_language';

  String _baseUrl = AppConfig.defaultBaseUrl;
  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('en');
  bool _isServerConnected = false;
  bool _isCheckingConnection = false;
  bool _isWakingUp = false;

  String get baseUrl => _baseUrl;
  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isServerConnected => _isServerConnected;
  bool get isCheckingConnection => _isCheckingConnection;
  bool get isWakingUp => _isWakingUp;

  SettingsProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _baseUrl = prefs.getString(_keyBaseUrl) ?? AppConfig.defaultBaseUrl;
      
      final themeIndex = prefs.getInt(_keyThemeMode);
      if (themeIndex != null && themeIndex >= 0 && themeIndex < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[themeIndex];
      }
      
      final langCode = prefs.getString(_keyLanguage);
      if (langCode != null) {
        _locale = Locale(langCode);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setBaseUrl(String newUrl) async {
    _baseUrl = newUrl.trim();
    if (_baseUrl.endsWith('/')) {
      _baseUrl = _baseUrl.substring(0, _baseUrl.length - 1);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, _baseUrl);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
  }

  Future<void> setLocale(Locale loc) async {
    _locale = loc;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, loc.languageCode);
  }

  void setConnectionStatus(bool connected) {
    _isServerConnected = connected;
    notifyListeners();
  }

  void setIsCheckingConnection(bool checking) {
    _isCheckingConnection = checking;
    if (!checking) _isWakingUp = false;
    notifyListeners();
  }

  void setWakingUp(bool waking) {
    if (_isWakingUp != waking) {
      _isWakingUp = waking;
      notifyListeners();
    }
  }
}
