import 'package:flutter/material.dart';

class LanguageProvider extends ChangeNotifier {
  String _selectedLanguageInput = "en_US";
  String _selectedLanguageOutput = "es_ES";

  String get selectedLanguageInput => _selectedLanguageInput;
  String get selectedLanguageOutput => _selectedLanguageOutput;

  void setSelectedLanguageInput(String value) {
    _selectedLanguageInput = value;
    notifyListeners();
  }

  void setSelectedLanguageOutput(String value) {
    _selectedLanguageOutput = value;
    notifyListeners();
  }
}
