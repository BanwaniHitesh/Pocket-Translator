import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> translate(String text, String? source, String? target) async {
  final response = await http.post(
    Uri.parse('http://localhost:5000/translate'),
    headers: {'Content-Type': 'application/json'},
    body:
        '{"q": "$text", "source": "$source", "target": "$target", "format": "text"}',
  );
  return jsonDecode(response.body)['translatedText'];
}
