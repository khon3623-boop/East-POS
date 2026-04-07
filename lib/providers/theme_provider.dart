import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellappp/core/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'easypos_theme_mode';
  final SharedPreferences _prefs;

  ThemeProvider(this._prefs) {
    _loadTheme();
  }

  static Future<ThemeProvider> init() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeProvider(prefs);
  }

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void _loadTheme() {
    _isDarkMode = _prefs.getBool(_themeKey) ?? false;
    _applyTheme();
  }

  Future<void> toggleTheme(bool isDark) async {
    _isDarkMode = isDark;
    await _prefs.setBool(_themeKey, isDark);
    _applyTheme();
    notifyListeners();
  }

  void _applyTheme() {
    if (_isDarkMode) {
      AppTheme.setDarkMode();
    } else {
      AppTheme.setLightMode();
    }
  }
}
