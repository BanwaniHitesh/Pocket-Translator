import 'package:flutter/material.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';

class NewTranslationService {
  final _modelManager = OnDeviceTranslatorModelManager();

  void translate(
    String text,
    TranslateLanguage sourceLanguage,
    TranslateLanguage targetLanguage,
    BuildContext context,
    void Function(String) onResult,
  ) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      bool isSourceDownloaded = await _modelManager.isModelDownloaded(
        sourceLanguage.bcpCode,
      );
      if (!isSourceDownloaded) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Downloading language')),
        );
        await _modelManager.downloadModel(
          sourceLanguage.bcpCode,
          isWifiRequired: false,
        );
      }
      bool isTargetDownloaded = await _modelManager.isModelDownloaded(
        targetLanguage.bcpCode,
      );
      if (!isTargetDownloaded) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Downloading language')),
        );
        await _modelManager.downloadModel(
          targetLanguage.bcpCode,
          isWifiRequired: false,
        );
      }

      final transaltor = OnDeviceTranslator(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      final String result = await transaltor.translateText(text);
      onResult(result);
      await transaltor.close();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Something went wrong")));
      }
    }
  }
}
