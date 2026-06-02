import 'package:flutter/material.dart';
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
    required this.api,
    required this.size,
    required this.landscapeContext,
    required this.inputController,
    required this.outputController,
    required this.inputFocusNode,
    required this.selectedLanguageInput,
    required this.selectedLanguageOutput,
  });

  final bool isDarkModeEnabled;
  final String api;
  final Size size;
  final BuildContext landscapeContext;
  final TextEditingController inputController;
  final TextEditingController outputController;
  final FocusNode inputFocusNode;
  final String selectedLanguageInput;
  final String selectedLanguageOutput;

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
                      widget.inputController.text = await turnOnMic(
                        widget.selectedLanguageInput,
                        widget.landscapeContext,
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
                      widget.selectedLanguageOutput,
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
                  // await translate(_inputController.text);
                  String translatedText = await translate(
                    widget.api,
                    widget.inputController.text,
                    widget.selectedLanguageInput.split("_")[0],
                    widget.selectedLanguageOutput.split("_")[0],
                    widget.landscapeContext,
                  );
                  setState(() {
                    widget.outputController.text = translatedText;
                  });
                  await Provider.of<HiveProvider>(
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



// Widget buildLandscapeLayout(Size size, BuildContext landscapeContext, TextEditingController inputController, TextEditingController outputController, FocusNode inputFocusNode) {
//     return Column(
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             NewTextField(
//               width: size.width * 0.45 < 500 ? size.width * 0.45 : 500,
//               border: Border.all(color: Colors.grey),
//               focusNode: inputFocusNode,
//               alignment: Alignment.bottomCenter,
//               height: size.height * 0.3,
//               controller: inputController,
//               hintText: "Enter text",
//               icon: IconButton(
//                 icon: const Icon(Icons.mic),
//                 onPressed: () async {
//                   isListening = !isListening;
//                   if (isListening) {
//                     inputController.text = await turnOnMic(
//                       _selectedLanguageInput,
//                       landscapeContext,
//                     );
//                   } else {
//                     turnOffMic();
//                   }
//                 },
//               ),
//             ),
//             // const SizedBox(width: 20),
//             NewTextField(
//               width: size.width * 0.45 < 500 ? size.width * 0.45 : 500,
//               readOnly: true,
//               height: size.height * 0.3,
//               alignment: Alignment.bottomCenter,
//               controller: outputController,
//               hintText: "Output",
//               border: Border.all(color: Colors.grey),
//               icon: IconButton(
//                 icon: const Icon(Icons.volume_up),
//                 onPressed: () {
//                   speak(outputController.text, _selectedLanguageOutput);
//                 },
//               ),
//             ),
//           ],
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             InkWell(
//               onTap: () async {
//                 // await translate(_inputController.text);
//                 String translatedText = await translate(
//                   inputController.text,
//                   _selectedLanguageInput.split("_")[0],
//                   _selectedLanguageOutput.split("_")[0],
//                 );
//                 setState(() {
//                   outputController.text = translatedText;
//                 });
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color.fromARGB(255, 80, 173, 248),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Text(
//                   "Translate",
//                   style: TextStyle(color: Colors.white, fontSize: 16),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 20),
//             InkWell(
//               onTap: () {
//                 setState(() {
//                   _inputController.text = "";
//                   _outputController.text = "";
//                 });
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color.fromARGB(255, 80, 173, 248),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Text(
//                   "Clear",
//                   style: TextStyle(color: Colors.white, fontSize: 16),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }