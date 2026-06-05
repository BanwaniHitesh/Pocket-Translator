import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:pocket_translator/components/input_output_text_field.dart';
import 'package:pocket_translator/helpers/debouncer.dart';
import 'package:pocket_translator/helpers/translate.dart';
import 'package:pocket_translator/helpers/speak_function.dart';
import 'package:pocket_translator/helpers/mic_function.dart';
import 'package:pocket_translator/helpers/hive_function.dart';
import 'package:provider/provider.dart';

class PortraitLayout extends StatefulWidget {
  const PortraitLayout({
    super.key,
    required this.isDarkModeEnabled,
    required this.size,
    required this.portraitContext,
    required this.inputController,
    required this.outputController,
    required this.inputFocusNode,
    required this.selectedLanguageInput,
    required this.selectedLanguageOutput,
    // required this.api,
  });

  final bool isDarkModeEnabled; // final String api;
  final Size size;
  final BuildContext portraitContext;
  final TextEditingController inputController;
  final TextEditingController outputController;
  final FocusNode inputFocusNode;
  final TranslateLanguage selectedLanguageInput;
  final TranslateLanguage selectedLanguageOutput;

  @override
  State<PortraitLayout> createState() => _PortraitLayoutState();
}

class _PortraitLayoutState extends State<PortraitLayout> {
  bool isButtonPressed = false;
  bool isListening = false;
  String allLanguages = " ";
  final Debouncer debouncer = Debouncer(milliSeconds: 2000);

  void translateAutomatically() {
    debouncer.run(() {
      if (widget.inputController.text.isNotEmpty) {
        // print(widget.inputController.value);
        // await translate(_inputController.text);
        NewTranslationService().translate(
          // widget.api,
          widget.inputController.text,
          widget.selectedLanguageInput,
          widget.selectedLanguageOutput,
          widget.portraitContext,
          (text) async {
            setState(() {
              widget.outputController.text = text;
            });
          },
        );
      } else {
        setState(() {
          widget.outputController.text = '';
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    widget.inputController.addListener(translateAutomatically);
  }

  @override
  void dispose() {
    widget.inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          NewTextField(
            border: Border.all(
              color: widget.isDarkModeEnabled ? Colors.grey : Colors.black,
            ),
            textColor: widget.isDarkModeEnabled ? Colors.white : Colors.black,
            focusNode: widget.inputFocusNode,
            alignment: Alignment.bottomCenter,
            height: widget.size.height * 0.3,
            controller: widget.inputController,
            hintText: "Enter text",
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    widget.inputController.text = '';
                  },
                  icon: Icon(
                    Icons.cancel,
                    color: widget.isDarkModeEnabled
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.mic,
                    color: widget.isDarkModeEnabled
                        ? Colors.white
                        : Colors.black,
                  ),
                  onPressed: () async {
                    isListening = !isListening;
                    if (isListening) {
                      await turnOnMic(
                        widget.selectedLanguageInput.bcpCode,
                        widget.portraitContext,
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
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: isButtonPressed
                    ? null
                    : () async {
                        isButtonPressed = true;
                        NewTranslationService().translate(
                          // widget.api,
                          widget.inputController.text,
                          widget.selectedLanguageInput,
                          widget.selectedLanguageOutput,
                          widget.portraitContext,
                          (text) {
                            setState(() {
                              widget.outputController.text = text;
                            });
                          },
                        );
                        isButtonPressed = false;
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isDarkModeEnabled
                        ? Colors.grey[700]
                        : Color.fromARGB(255, 80, 173, 248),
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
                onTap: () async {
                  await Provider.of<HiveProvider>(
                    // ignore: use_build_context_synchronously
                    context,
                    listen: false,
                  ).addToHistory(
                    widget.inputController.text,
                    widget.outputController.text,
                  );
                  // setState(() {
                  //   widget.inputController.text = "";
                  //   widget.outputController.text = "";
                  // });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isDarkModeEnabled
                        ? Colors.grey[700]
                        : Color.fromARGB(255, 80, 173, 248),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Save to History",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          NewTextField(
            readOnly: true,
            textColor: widget.isDarkModeEnabled ? Colors.white : Colors.black,
            height: widget.size.height * 0.3,
            alignment: Alignment.topCenter,
            controller: widget.outputController,
            hintText: "Output",
            border: Border.all(
              color: widget.isDarkModeEnabled ? Colors.grey : Colors.black,
            ),
            icon: IconButton(
              icon: Icon(
                Icons.volume_up,
                color: widget.isDarkModeEnabled ? Colors.white : Colors.black,
              ),
              onPressed: () async {
                await speak(
                  widget.outputController.text,
                  newLanguageMap[(widget.selectedLanguageOutput)] ?? "en_US",
                  widget.portraitContext,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
