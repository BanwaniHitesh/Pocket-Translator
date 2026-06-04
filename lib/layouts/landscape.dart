import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pocket_translator/components/input_output_text_field.dart';
import 'package:pocket_translator/helpers/translate.dart';
import 'package:pocket_translator/helpers/speak_function.dart';
import 'package:pocket_translator/helpers/mic_function.dart';
import 'package:pocket_translator/helpers/hive_function.dart';
import 'package:provider/provider.dart';

class LandscapeLayout extends StatefulWidget {
  const LandscapeLayout({
    super.key,
    required this.isDarkModeEnabled,
    // required this.api,
    required this.size,
    required this.landscapeContext,
    required this.inputController,
    required this.outputController,
    required this.inputFocusNode,
    required this.selectedLanguageInput,
    required this.selectedLanguageOutput,
  });

  // final String api;
  final bool isDarkModeEnabled;
  final Size size;
  final BuildContext landscapeContext;
  final TextEditingController inputController;
  final TextEditingController outputController;
  final FocusNode inputFocusNode;
  final TranslateLanguage selectedLanguageInput;
  final TranslateLanguage selectedLanguageOutput;

  @override
  State<LandscapeLayout> createState() => _LandscapeLayoutState();
}

class _LandscapeLayoutState extends State<LandscapeLayout> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NewTextField(
                width: widget.size.width * 0.45 < 500
                    ? widget.size.width * 0.45
                    : 500,
                border: Border.all(
                  color: widget.isDarkModeEnabled ? Colors.grey : Colors.black,
                ),
                textColor: widget.isDarkModeEnabled
                    ? Colors.white
                    : Colors.black,
                focusNode: widget.inputFocusNode,
                alignment: Alignment.bottomCenter,
                height: widget.size.height * 0.3,
                controller: widget.inputController,
                hintText: "Enter text",
                icon: IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () async {
                    isListening = !isListening;
                    if (isListening) {
                      await turnOnMic(
                        widget.selectedLanguageInput.bcpCode,
                        widget.landscapeContext,
                        (text) {
                          setState(() {
                            widget.inputController.text = text;
                          });
                        },
                      );
                    } else {
                      turnOffMic();
                    }
                  },
                ),
              ),
              // const SizedBox(width: 20),
              NewTextField(
                textColor: widget.isDarkModeEnabled
                    ? Colors.white
                    : Colors.black,
                width: widget.size.width * 0.45 < 500
                    ? widget.size.width * 0.45
                    : 500,
                readOnly: true,
                height: widget.size.height * 0.3,
                alignment: Alignment.bottomCenter,
                controller: widget.outputController,
                hintText: "Output",
                border: Border.all(
                  color: widget.isDarkModeEnabled ? Colors.grey : Colors.black,
                ),
                icon: IconButton(
                  icon: Icon(
                    Icons.volume_up,
                    color: widget.isDarkModeEnabled
                        ? Colors.white
                        : Colors.black,
                  ),
                  onPressed: () async {
                    await speak(
                      widget.outputController.text,
                      widget.selectedLanguageOutput.bcpCode,
                      widget.landscapeContext,
                    );
                  },
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onDoubleTap: () {},
                onLongPress: () {},
                onTap: () async {
                  String translatedText = "";
                  // await translate(_inputController.text);
                  NewTranslationService().translate(
                    // widget.api,
                    widget.inputController.text,
                    widget.selectedLanguageInput,
                    widget.selectedLanguageOutput,
                    widget.landscapeContext,
                    (text) {
                      setState(() {
                        translatedText = text;
                        widget.outputController.text = text;
                      });
                    },
                  );

                  await Provider.of<HiveProvider>(
                    // ignore: use_build_context_synchronously
                    context,
                    listen: false,
                  ).addToHistory(widget.inputController.text, translatedText);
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
                    widget.inputController.text = "";
                    widget.outputController.text = "";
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
      ),
    );
  }
}
