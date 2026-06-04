import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class LanguageProvider extends ChangeNotifier {
  TranslateLanguage _selectedLanguageInput = TranslateLanguage.english;
  TranslateLanguage _selectedLanguageOutput = TranslateLanguage.spanish;

  TranslateLanguage get selectedLanguageInput => _selectedLanguageInput;
  TranslateLanguage get selectedLanguageOutput => _selectedLanguageOutput;

  void setSelectedLanguageInput(TranslateLanguage value) {
    _selectedLanguageInput = value;
    notifyListeners();
  }

  void setSelectedLanguageOutput(TranslateLanguage value) {
    _selectedLanguageOutput = value;
    notifyListeners();
  }
}
