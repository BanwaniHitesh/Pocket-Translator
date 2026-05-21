import 'package:provider/provider.dart';
import 'package:pocket_translator/language_provider.dart';
import 'helpers.dart';
import 'package:pocket_translator/components/input_output_text_field.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool available = false;

  bool micPermissionGranted = false;
  bool isListening = false;

  Future<void> micInitialize() async {
    available = await stt.SpeechToText().initialize(
      onStatus: (status) => debugPrint("Speech recognition status: $status"),
      onError: (error) => debugPrint("Speech recognition error: $error"),
    );
  }

  // ignore: non_constant_identifier_names
  Future<void> turnOnMic() async {
    if (!micPermissionGranted) {
      var status = await Permission.microphone.request();
      if (status.isGranted) {
        micPermissionGranted = true;
        stt.SpeechToText speech = stt.SpeechToText();
        micInitialize();
        if (available) {
          print("Speech recognition is available");
          _outputController.text = "Listening...";
          // Start listening for speech input
          speech.listen(
            onResult: (result) {
              setState(() {
                _inputController.text = result.recognizedWords;
              });
              print("Recognized words: ${result.recognizedWords}");
            },
            localeId: _selectedLanguageInput,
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

  Future<void> turnOffMic() async {
    stt.SpeechToText speech = stt.SpeechToText();
    speech.stop();
  }

  String _selectedLanguageInput = "en_US";
  String _selectedLanguageOutput = "es_ES";
  final FocusNode _inputFocusNode = FocusNode();

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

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
        body: ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider(),
          builder: (context, child) {
            return Column(
              children: [
                MyDropDownMenu(inputFocusNode: _inputFocusNode),
                NewTextField(
                  focusNode: _inputFocusNode,
                  alignment: Alignment.bottomCenter,
                  height: size.height * 0.3,
                  controller: _inputController,
                  hintText: "Enter text",
                  icon: IconButton(
                    icon: const Icon(Icons.mic),
                    onPressed: () {
                      isListening = !isListening;
                      if (isListening) {
                        turnOnMic();
                      } else {
                        turnOffMic();
                      }
                    },
                  ),
                ),
                Consumer(
                  builder: (ctx, _, _) {
                    _selectedLanguageInput = Provider.of<LanguageProvider>(
                      context,
                      listen: true,
                    ).selectedLanguageInput;
                    _selectedLanguageOutput = Provider.of<LanguageProvider>(
                      context,
                      listen: true,
                    ).selectedLanguageOutput;
                    return Text(
                      "Selected Input: $_selectedLanguageInput, Selected Output: $_selectedLanguageOutput",
                    );
                  },
                ),
                InkWell(
                  onTap: () async {
                    // await translate(_inputController.text);
                    String translatedText = await translate(
                      _inputController.text,
                      _selectedLanguageInput.split("_")[0],
                      _selectedLanguageOutput.split("_")[0],
                    );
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
                NewTextField(
                  readOnly: true,
                  height: null,
                  alignment: Alignment.topCenter,
                  controller: _outputController,
                  hintText: "Output",
                  icon: IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: () {
                      speak(_outputController.text, _selectedLanguageOutput);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
