import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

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
                          // Clear the text field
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
