import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> translate(
  String api,
  String text,
  String? source,
  String? target,
  BuildContext context,
) async {
  final translator = ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text("Translating...")));
  try {
    final response = await http.post(
      Uri.parse(api),
      headers: {'Content-Type': 'application/json'},
      body:
          '{"q": "$text", "source": "$source", "target": "en", "format": "text"}',
    );
    final responseData = await http.post(
      Uri.parse(api),
      headers: {'Content-Type': 'application/json'},
      body:
          '{"q": "${jsonDecode(response.body)['translatedText']}", "source": "en", "target": "$target", "format": "text"}',
    );
    translator.close();
    return jsonDecode(responseData.body)['translatedText'];
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Translation failed. Please try again.")),
      );
    }
    return "";
  } finally {
    translator.close();
  }
}
