import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/language_provider.dart';

List<DropdownMenuItem<String>> items = [
  const DropdownMenuItem(value: "en_US", child: Text("English")),
  const DropdownMenuItem(value: "es_ES", child: Text("Spanish")),
  const DropdownMenuItem(value: "fr_FR", child: Text("French")),
  const DropdownMenuItem(value: "hi_IN", child: Text("Hindi")),
];

class MyDropDownMenu extends StatefulWidget {
  const MyDropDownMenu({super.key, required this.inputFocusNode});

  final FocusNode inputFocusNode;

  @override
  State<MyDropDownMenu> createState() => _MyDropDownMenuState();
}

class _MyDropDownMenuState extends State<MyDropDownMenu> {
  String? selectedLanguageInput = "en_US";
  String? selectedLanguageOutput = "es_ES";

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DropdownButton(
          items: items,
          onChanged: (value) {
            setState(() {
              selectedLanguageInput = value;
            });
            Provider.of<LanguageProvider>(
              context,
              listen: false,
            ).setSelectedLanguageInput(value ?? "en_US");
            widget.inputFocusNode.requestFocus();
          },
          value: selectedLanguageInput,
        ),
        InkWell(
          child: Icon(Icons.compare_arrows_rounded, size: 30),
          onTap: () {
            setState(() {
              String? temp = selectedLanguageInput;
              selectedLanguageInput = selectedLanguageOutput;
              selectedLanguageOutput = temp;
            });
          },
        ),
        DropdownButton(
          items: items,
          onChanged: (value) {
            setState(() {
              selectedLanguageOutput = value;
            });
            Provider.of<LanguageProvider>(
              context,
              listen: false,
            ).setSelectedLanguageOutput(value ?? "hi_IN");
            widget.inputFocusNode.requestFocus();
          },
          value: selectedLanguageOutput,
        ),
      ],
    );
  }
}
