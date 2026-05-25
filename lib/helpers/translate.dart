import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> translate(
  String text,
  String? source,
  String? target,
  BuildContext context,
) async {
  final translator = ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text("Translating...")));

  final response = await http.post(
    Uri.parse('http://localhost:5000/translate'),
    headers: {'Content-Type': 'application/json'},
    body:
        '{"q": "$text", "source": "$source", "target": "en", "format": "text"}',
  );
  print(response.body);
  final responseData = await http.post(
    Uri.parse('http://localhost:5000/translate'),
    headers: {'Content-Type': 'application/json'},
    body:
        '{"q": "${jsonDecode(response.body)['translatedText']}", "source": "en", "target": "$target", "format": "text"}',
  );
  translator.close();
  print(responseData.body);
  return jsonDecode(responseData.body)['translatedText'];
}
