import 'package:pocket_translator/helpers/mic_function.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/language_provider.dart';
import 'helpers/translate.dart';
import 'helpers/speak_function.dart';
import 'package:pocket_translator/components/input_output_text_field.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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
    Orientation orientation = MediaQuery.of(context).orientation;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Pocket Translator"),
          backgroundColor: const Color.fromARGB(255, 80, 173, 248),
        ),
        body: ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider(),
          builder: (notifierContext, child) {
            return Column(
              children: [
                Consumer(
                  builder: (ctx, _, _) {
                    _selectedLanguageInput = Provider.of<LanguageProvider>(
                      ctx,
                      listen: true,
                    ).selectedLanguageInput;
                    _selectedLanguageOutput = Provider.of<LanguageProvider>(
                      ctx,
                      listen: true,
                    ).selectedLanguageOutput;
                    return MyDropDownMenu(inputFocusNode: _inputFocusNode);
                  },
                ),
                OrientationBuilder(
                  builder: (orientationContext, _) {
                    return orientation == Orientation.portrait
                        ? _buildPortraitLayout(size, notifierContext)
                        : _buildLandscapeLayout(size, notifierContext);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(Size size, BuildContext landscapeContext) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NewTextField(
              width: size.width * 0.45 < 500 ? size.width * 0.45 : 500,
              border: Border.all(color: Colors.grey),
              focusNode: _inputFocusNode,
              alignment: Alignment.bottomCenter,
              height: size.height * 0.3,
              controller: _inputController,
              hintText: "Enter text",
              icon: IconButton(
                icon: const Icon(Icons.mic),
                onPressed: () async {
                  isListening = !isListening;
                  if (isListening) {
                    _inputController.text = await turnOnMic(
                      _selectedLanguageInput,
                      landscapeContext,
                    );
                  } else {
                    turnOffMic();
                  }
                },
              ),
            ),
            // const SizedBox(width: 20),
            NewTextField(
              width: size.width * 0.45 < 500 ? size.width * 0.45 : 500,
              readOnly: true,
              height: size.height * 0.3,
              alignment: Alignment.bottomCenter,
              controller: _outputController,
              hintText: "Output",
              border: Border.all(color: Colors.grey),
              icon: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () {
                  speak(_outputController.text, _selectedLanguageOutput);
                },
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
            const SizedBox(width: 20),
            InkWell(
              onTap: () {
                setState(() {
                  _inputController.text = "";
                  _outputController.text = "";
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
                  "Clear",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPortraitLayout(Size size, BuildContext portraitContext) {
    return Column(
      children: [
        NewTextField(
          border: Border.all(color: Colors.grey),
          focusNode: _inputFocusNode,
          alignment: Alignment.bottomCenter,
          height: size.height * 0.3,
          controller: _inputController,
          hintText: "Enter text",
          icon: IconButton(
            icon: const Icon(Icons.mic),
            onPressed: () async {
              isListening = !isListening;
              if (isListening) {
                _inputController.text = await turnOnMic(
                  _selectedLanguageInput,
                  portraitContext,
                );
              } else {
                turnOffMic();
              }
            },
          ),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
            const SizedBox(width: 20),
            InkWell(
              onTap: () {
                setState(() {
                  _inputController.text = "";
                  _outputController.text = "";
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
                  "Clear",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
        NewTextField(
          readOnly: true,
          height: size.height * 0.3,
          alignment: Alignment.topCenter,
          controller: _outputController,
          hintText: "Output",
          border: Border.all(color: Colors.grey),
          icon: IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () {
              speak(_outputController.text, _selectedLanguageOutput);
            },
          ),
        ),
      ],
    );
  }
}
