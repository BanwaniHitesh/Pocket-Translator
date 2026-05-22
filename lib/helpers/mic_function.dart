import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/material.dart';

bool micPermissionGranted = false;
bool isListening = false;
bool available = false;
stt.SpeechToText? speech;

Future<void> micInitialize() async {
  available = await speech!.initialize();
}

Future<void> micPermission(BuildContext context) async {
  if (kIsWeb) {
    print("Web platform detected, requesting microphone permission...");
    var status = await Permission.microphone.request();
    print("Permission completed");
    if (status.isGranted) {
      micPermissionGranted = true;
      speech = stt.SpeechToText();
      await micInitialize();
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Microphone permission denied")),
        );
      }
    }
  } else {
    var status = await Permission.microphone.status;
    if (status.isGranted) {
      micPermissionGranted = true;
      speech = stt.SpeechToText();
      await micInitialize();
    } else {
      var requestStatus = await Permission.microphone.request();
      if (requestStatus.isGranted) {
        micPermissionGranted = true;
        speech = stt.SpeechToText();
        await micInitialize();
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Microphone permission denied")),
          );
        }
      }
    }
  }
}

bool snackbarShown = false;

Future<String> turnOnMic(String inputLanguage, BuildContext context) async {
  String recognizedWords = "";
  if (!micPermissionGranted) {
    await micPermission(context);
    print("Permission Asked");
  }
  if (available) {
    print("Starting speech recognition...");
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("listening...")));
    }
    // Start listening for speech input
    await speech!.listen(
      onResult: (result) {
        recognizedWords = result.recognizedWords;
      },
      listenOptions: stt.SpeechListenOptions(
        localeId: inputLanguage,
        autoPunctuation: true,
      ),
    );
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Speech recognition not available")),
      );
    }
  }
  debugPrint("Recognized words: $recognizedWords");
  return recognizedWords;
}

Future<void> turnOffMic() async {
  debugPrint("Stopping speech recognition...");
  if (speech != null) {
    await speech!.stop();
  }
}
