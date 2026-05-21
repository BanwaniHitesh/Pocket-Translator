import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<String> translate(String text) async {
    final response = await http.post(
      Uri.parse('http://localhost:5000/translate'),
      headers: {'Content-Type': 'application/json'},
      body:
          '{"q": "$text", "source": "${selectedLanguageInput?.split("_")[0]}", "target": "${selectedLanguageOutput?.split("_")[0]}", "format": "text"}',
    );
    return jsonDecode(response.body)['translatedText'];
  }

  TextEditingController _inputController = TextEditingController();
  TextEditingController _outputController = TextEditingController();

  List<DropdownMenuItem<String>> items = [
    const DropdownMenuItem(value: "en_US", child: Text("English")),
    const DropdownMenuItem(value: "es_ES", child: Text("Spanish")),
    const DropdownMenuItem(value: "fr_FR", child: Text("French")),
    const DropdownMenuItem(value: "hi_IN", child: Text("Hindi")),
  ];

  bool micPermissionGranted = false;

  // ignore: non_constant_identifier_names
  Future<void> TurnOnMic() async {
    if (!micPermissionGranted) {
      var status = await Permission.microphone.request();
      if (status.isGranted) {
        micPermissionGranted = true;
        stt.SpeechToText speech = stt.SpeechToText();
        bool available = await speech.initialize(
          onStatus: (status) =>
              debugPrint("Speech recognition status: $status"),
          onError: (error) => debugPrint("Speech recognition error: $error"),
        );
        if (available) {
          print("Speech recognition is available");
          _outputController.text = "Listening...";
          // Start listening for speech input
          speech.listen(
            onResult: (result) {
              print("Recognized words: ${result.recognizedWords}");
            },
            localeId: selectedLanguageInput,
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

  void speak(String text) {
    FlutterTts flutterTts = FlutterTts();
    flutterTts.setLanguage(selectedLanguageOutput!);
    flutterTts.speak(text);
  }

  String? selectedLanguageInput = "en_US";
  String? selectedLanguageOutput = "en_US";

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
            GestureDetector(
              onTap: () async {
                // await translate(_inputController.text);
                String translatedText = await translate(_inputController.text);
                setState(() {
                  _outputController.text = translatedText;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 80, 173, 248),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "Translate",
                  style: TextStyle(color: Colors.white, fontSize: 16),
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
                          speak(_outputController.text);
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
