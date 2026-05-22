import 'package:flutter_tts/flutter_tts.dart';

void speak(String text, String language) {
  FlutterTts flutterTts = FlutterTts();
  flutterTts.isLanguageAvailable(language.replaceAll("_", "-")).then((
    available,
  ) {
    if (available) {
      flutterTts.setLanguage(language.replaceAll("_", "-"));
      flutterTts.speak(text);
    }
  });
}
