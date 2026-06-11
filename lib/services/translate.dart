import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/providers/language_provider.dart';
import 'package:pocket_translator/helpers/debouncer.dart';

class NewTranslationService {
  final _modelManager = OnDeviceTranslatorModelManager();

  static CancelableOperation<void>? _activeOperation;
  static int _operationId = 0;

  void executeTranslate(
    String text,
    TranslateLanguage sourceLanguage,
    TranslateLanguage targetLanguage,
    BuildContext context,
    FocusNode inputFocus,
    void Function(String) onResult,
  ) {
    if (_activeOperation != null && !_activeOperation!.isCompleted) {
      _activeOperation?.cancel();
      // return;
    }
    _operationId++;
    int currentId = _operationId;

    _activeOperation = CancelableOperation.fromFuture(
      translate(text, sourceLanguage, targetLanguage, context, inputFocus, (
        result,
      ) {
        if (_operationId == currentId) {
          onResult(result);
        }
      }),
      onCancel: () => {},
    );
  }

  static void translateAutomatically(
    TextEditingController inputController,
    Debouncer debouncer,
    BuildContext context,
    BuildContext layoutContext,
    FocusNode inputFocusNode,
    void Function(String) action,
  ) {
    final translateService = NewTranslationService();
    debouncer.run(() {
      if (inputController.text.isNotEmpty) {
        translateService.executeTranslate(
          inputController.text,
          context.read<LanguageProvider>().selectedLanguageInput,
          context.read<LanguageProvider>().selectedLanguageOutput,
          layoutContext,
          inputFocusNode,
          action,
        );
      } else {
        action;
      }
    });
  }

  Future<void> translate(
    String text,
    TranslateLanguage sourceLanguage,
    TranslateLanguage targetLanguage,
    BuildContext context,
    FocusNode inputFocus,
    void Function(String) onResult,
  ) async {
    inputFocus.unfocus();

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    bool isConnected = await InternetConnectionChecker.instance.hasConnection;
    try {
      bool isSourceDownloaded = await _modelManager.isModelDownloaded(
        sourceLanguage.bcpCode,
      );
      if (!isSourceDownloaded) {
        if (isConnected) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('Downloading language'),
              duration: Duration(days: 1),
            ),
          );
          await _modelManager.downloadModel(
            sourceLanguage.bcpCode,
            isWifiRequired: false,
          );
          scaffoldMessenger.hideCurrentSnackBar();
        } else {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text(
                'Please turn on Internet to Download language and Try again',
              ),
            ),
          );
          return;
        }
      }
      bool isTargetDownloaded = await _modelManager.isModelDownloaded(
        targetLanguage.bcpCode,
      );
      if (!isTargetDownloaded) {
        if (isConnected) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('Downloading language'),
              duration: Duration(days: 1),
            ),
          );
          await _modelManager.downloadModel(
            targetLanguage.bcpCode,
            isWifiRequired: false,
          );
          scaffoldMessenger.hideCurrentSnackBar();
        } else {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text(
                'Please turn on Internet to Download language and Try again',
              ),
            ),
          );
          return;
        }
      }

      final transaltor = OnDeviceTranslator(
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Translating')));
      final String result = await transaltor.translateText(text);
      onResult(result);
      await transaltor.close();
      scaffoldMessenger.hideCurrentSnackBar();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Something went wrong")));
      }
    }
  }
}
