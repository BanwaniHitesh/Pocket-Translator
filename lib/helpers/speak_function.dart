import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

Future<void> speak(String text, String language, BuildContext context) async {
  FlutterTts flutterTts = FlutterTts();

  flutterTts.isLanguageAvailable(language.replaceAll("_", "-")).then((
    available,
  ) {
    if (available) {
      flutterTts.setLanguage(language.replaceAll("_", "-"));
      flutterTts.speak(text);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Selected language not supported for speech"),
          ),
        );
      }
    }
  });
}
