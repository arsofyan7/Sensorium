import 'package:flutter/material.dart';

class StateManager extends ChangeNotifier {
  bool _isCalibrating = false;
  bool get isCalibrating => _isCalibrating;

  void setCalibrating(bool value) {
    _isCalibrating = value;
    notifyListeners();
  }

  // Example: Theme management or other global state
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
