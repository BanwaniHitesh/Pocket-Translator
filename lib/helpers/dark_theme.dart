import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DarkThemeProvider extends ChangeNotifier {
  static final Box darkModeBox = Hive.box('DarkModeBox');
  bool _isDarkModeEnabled = darkModeBox.get(
    'isDarkModeEnabled',
    defaultValue: false,
  );

  bool get isDarkModeEnabled => _isDarkModeEnabled;

  void toggleDarkMode() {
    _isDarkModeEnabled = !_isDarkModeEnabled;
    darkModeBox.put('isDarkModeEnabled', _isDarkModeEnabled);
    notifyListeners();
  }
}
