import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/material.dart';

bool micPermissionGranted = false;
// bool isListening = false;
bool available = false;
bool snackbarShown = false;
late stt.SpeechToText speech;

bool isListening() {
  try {
    if (speech.isListening) return true;
  } catch (e) {
    return false;
  }
  return false;
}

Future<void> micInitialize() async {
  available = await speech.initialize();
}

Future<void> micPermission(BuildContext context) async {
  if (kIsWeb) {
    var status = await Permission.microphone.request();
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

Future<void> turnOnMic(
  String inputLanguage,
  BuildContext context,
  void Function(String) onSpeechRecognized,
) async {
  if (!micPermissionGranted) {
    await micPermission(context);
  }
  if (available) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("listening...")));
    }
    // Start listening for speech input
    await speech.listen(
      onResult: (result) {
        onSpeechRecognized(result.recognizedWords);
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
}

Future<void> turnOffMic() async {
  if (isListening()) {
    await speech.stop();
  }
}
