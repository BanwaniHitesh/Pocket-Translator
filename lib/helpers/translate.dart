import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class TranslationService {
  late final GenerativeModel _model;

  TranslationService() {
    const apiKey = String.fromEnvironment('GOOGLE_API_KEY');
    if (apiKey.isEmpty) {
      throw Exception(
        'Google API key is not set. Please set the GOOGLE_API_KEY environment variable.',
      );
    }
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(temperature: 0.1, topP: 0.2),
      systemInstruction: Content.system(
        "You are a helpful and precise assistant for translating text. Translate the given text to the target language while preserving the original meaning and context. Provide accurate translations that maintain the tone and style of the source text.",
      ),
    );
  }
  Future<String> translate(
    // String api,
    String text,
    String? source,
    String? target,
    BuildContext context,
  ) async {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Translating...")));
    }
    try {
      final prompt =
          "Translate the following text from ${source ?? 'the source language'} to ${target ?? 'the target language'}: $text";
      final content = [Content.text(prompt)];

      final response = await _model.generateContent(content);
      if (response.text == null || response.text!.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Translation failed: No response from the model."),
            ),
          );
        }
      }
      return response.text ?? "Translation failed: No response from the model.";
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Translation failed please try again.")),
        );
      }
      return "";
    }
  }
}
