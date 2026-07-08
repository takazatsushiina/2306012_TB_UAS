import 'package:flutter/material.dart';
import '../core/storage/token_storage.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _isDarkMode = TokenStorage.getDarkMode();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    TokenStorage.saveDarkMode(_isDarkMode);
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    TokenStorage.saveDarkMode(value);
    notifyListeners();
  }
}
