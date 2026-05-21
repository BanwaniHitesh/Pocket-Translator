import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';

Future<String> translate(String text, String? source, String? target) async {
  final response = await http.post(
    Uri.parse('http://localhost:5000/translate'),
    headers: {'Content-Type': 'application/json'},
    body:
        '{"q": "$text", "source": "$source", "target": "$target", "format": "text"}',
  );
  return jsonDecode(response.body)['translatedText'];
}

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

bool micPermissionGranted = false;
