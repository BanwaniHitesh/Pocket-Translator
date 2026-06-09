import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:pocket_translator/components/input_output_text_field.dart';
import 'package:pocket_translator/helpers/debouncer.dart';
import 'package:pocket_translator/providers/language_provider.dart';
import 'package:pocket_translator/services/translate.dart';
import 'package:pocket_translator/services/speak_function.dart';
import 'package:pocket_translator/services/mic_function.dart';
import 'package:pocket_translator/providers/hive_function.dart';
import 'package:pocket_translator/providers/dark_theme.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

class LandscapeLayout extends StatefulWidget {
  const LandscapeLayout({
    super.key,
    required this.size,
    required this.landscapeContext,
    required this.inputController,
    required this.outputController,
    required this.inputFocusNode,
  });

  final Size size;
  final BuildContext landscapeContext;
  final TextEditingController inputController;
  final TextEditingController outputController;
  final FocusNode inputFocusNode;

  @override
  State<LandscapeLayout> createState() => _LandscapeLayoutState();
}

class _LandscapeLayoutState extends State<LandscapeLayout> {
  bool isButtonPressed = false;
  bool isListening = false;
  // String allLanguages = " ";
  final Debouncer debouncer = Debouncer(milliSeconds: 2000);
  final NewTranslationService translationService = NewTranslationService();
  String lastValue = "";

  void translateAutomatically() {
    // print("listner added");
    if (lastValue != widget.inputController.text) {
      lastValue = widget.inputController.text;
      debouncer.run(() {
        if (widget.inputController.text.isNotEmpty) {
          NewTranslationService().translate(
            widget.inputController.text,
            context.read<LanguageProvider>().selectedLanguageInput,
            context.read<LanguageProvider>().selectedLanguageOutput,
            widget.landscapeContext,
            widget.inputFocusNode,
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
    } else {
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    widget.inputController.removeListener(translateAutomatically);
    widget.inputController.addListener(translateAutomatically);
  }

  @override
  void dispose() {
    widget.inputController.removeListener(translateAutomatically);
    widget.inputController.dispose();
    super.dispose();
  }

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
                  width: 2,
                  color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                      ? Colors.grey
                      : Color(0xFFEF6352),
                ),
                textColor: context.watch<DarkThemeProvider>().isDarkModeEnabled
                    ? Colors.white
                    : Colors.black,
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
                        color:
                            context.watch<DarkThemeProvider>().isDarkModeEnabled
                            ? Colors.white
                            : Color(0xFFEF6352),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.mic,
                        color:
                            context.watch<DarkThemeProvider>().isDarkModeEnabled
                            ? Colors.white
                            : Color(0xFFEF6352),
                      ),
                      onPressed: () async {
                        isListening = !isListening;
                        if (isListening) {
                          await turnOnMic(
                            context
                                .read<LanguageProvider>()
                                .selectedLanguageInput
                                .bcpCode,
                            // widget.selectedLanguageInput.bcpCode,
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
                  ],
                ),
              ),
              // const SizedBox(width: 20),
              NewTextField(
                width: widget.size.width * 0.45 < 500
                    ? widget.size.width * 0.45
                    : 500,
                readOnly: true,
                textColor: context.watch<DarkThemeProvider>().isDarkModeEnabled
                    ? Colors.white
                    : Colors.black,
                height: widget.size.height * 0.3,
                alignment: Alignment.bottomCenter,
                controller: widget.outputController,
                hintText: "Output",
                border: Border.all(
                  width: 2,
                  color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                      ? Colors.grey
                      : Color(0xFFEF6352),
                ),
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.volume_up,
                        color:
                            context.watch<DarkThemeProvider>().isDarkModeEnabled
                            ? Colors.white
                            : Color(0xFFEF6352),
                      ),
                      onPressed: () async {
                        await speak(
                          widget.outputController.text,
                          newLanguageMap[(context
                                  .read<LanguageProvider>()
                                  .selectedLanguageOutput)] ??
                              "en_US",
                          widget.landscapeContext,
                        );
                      },
                    ),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: widget.outputController.text),
                        );
                      },
                      icon: Icon(
                        Icons.copy,
                        color:
                            context.watch<DarkThemeProvider>().isDarkModeEnabled
                            ? Colors.white
                            : Color(0xFFEF6352),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
                          context
                              .read<LanguageProvider>()
                              .selectedLanguageInput,
                          context
                              .read<LanguageProvider>()
                              .selectedLanguageOutput,
                          widget.landscapeContext,
                          widget.inputFocusNode,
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
                    color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                        ? Colors.grey[700]
                        : Color(0xFFEF6352),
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
                  if (widget.inputController.text.isNotEmpty &&
                      widget.outputController.text.isNotEmpty) {
                    await context.read<HiveProvider>().addToHistory(
                      widget.inputController.text,
                      widget.outputController.text,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                        ? Colors.grey[700]
                        : Color(0xFFEF6352),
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
        ],
      ),
    );
  }
}
