import 'package:flutter/material.dart';

/// Holds the active [ThemeMode] and is persisted by the settings screen via
/// the per-user settings table (key `theme_mode`).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({ThemeMode mode = ThemeMode.system}) : _mode = mode;

  ThemeMode _mode;

  ThemeMode get mode => _mode;

  bool get isDark {
    switch (_mode) {
      case ThemeMode.dark:
        return true;
      case ThemeMode.light:
        return false;
      case ThemeMode.system:
        return false;
    }
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
