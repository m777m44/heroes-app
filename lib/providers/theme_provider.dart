import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._settingsBox)
      : _isDark = (_settingsBox.get('isDark') as bool?) ?? false;

  final Box<dynamic> _settingsBox;
  bool _isDark;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDarkMode(bool value) async {
    _isDark = value;
    await _settingsBox.put('isDark', value);
    notifyListeners();
  }
}