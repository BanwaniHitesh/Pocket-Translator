import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// if (status.isDenied) {
//   showDilogforMic(navigatorKey.currentContext!);
// } else if (status.isPermanentlyDenied) {
//   openAppSettings();
// } else if (status.isGranted) {
//   print("Microphone access already granted");
// }

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  TextEditingController _inputController = TextEditingController();
  TextEditingController _outputController = TextEditingController();

  List<DropdownMenuItem<String>> items = [
    const DropdownMenuItem(value: "en", child: Text("English")),
    const DropdownMenuItem(value: "es", child: Text("Spanish")),
    const DropdownMenuItem(value: "fr", child: Text("French")),
  ];

  bool micPermissionGranted = false;

  Future<void> TurnOnMic() async {
    if (!micPermissionGranted) {
      var status = await Permission.microphone.request();
      if (status.isGranted) {
        micPermissionGranted = true;
        stt.SpeechToText speech = stt.SpeechToText();
        bool available = await speech.initialize();
        if (available) {
          print("Speech recognition is available");
          _outputController.text = "Listening...";
          // Start listening for speech input
          speech.listen(
            onResult: (result) {
              print("Recognized words: ${result.recognizedWords}");
            },
          );
        } else {
          print("Speech recognition is not available");
        }
      } else {
        print("The user has denied the use of speech recognition.");
      }
    } else {
      print("Permission already granted");
    }
  }

  String? selectedLanguageInput = "en";
  String? selectedLanguageOutput = "en";

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Pocket Translator"),
          backgroundColor: const Color.fromARGB(255, 80, 173, 248),
        ),
        body: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DropdownButton(
                  items: items,
                  onChanged: (value) {
                    setState(() {
                      selectedLanguageInput = value;
                    });
                  },
                  value: selectedLanguageInput,
                ),

                Icon(Icons.compare_arrows_rounded, size: 30),
                DropdownButton(
                  items: items,
                  onChanged: (value) {
                    setState(() {
                      selectedLanguageOutput = value;
                    });
                  },
                  value: selectedLanguageOutput,
                ),
              ],
            ),
            SizedBox(
              height: size.height * 0.4,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    maxLines: null,
                    controller: _inputController,
                    decoration: InputDecoration(
                      hintText: "Enter text",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.mic),
                        onPressed: () {
                          TurnOnMic();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    maxLines: null,
                    controller: _outputController,
                    decoration: InputDecoration(
                      hintText: "Output",
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.volume_up),
                        onPressed: () {
                          // Clear the text field
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
