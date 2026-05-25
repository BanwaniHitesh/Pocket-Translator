import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/helpers/language_provider.dart';

List<DropdownMenuItem<String>> items = [
  const DropdownMenuItem(value: "sq_AL", child: Text("Albanian")),
  const DropdownMenuItem(value: "ar_SA", child: Text("Arabic")),
  const DropdownMenuItem(value: "az_AZ", child: Text("Azerbaijani")),
  const DropdownMenuItem(value: "eu_EU", child: Text("Basque")),
  const DropdownMenuItem(value: "bn_BD", child: Text("Bengali")),
  const DropdownMenuItem(value: "bg_BG", child: Text("Bulgarian")),
  const DropdownMenuItem(value: "ca_ES", child: Text("Catalan")),
  const DropdownMenuItem(value: "zh_CN", child: Text("Chinese")),
  const DropdownMenuItem(value: "cs_CZ", child: Text("Czech")),
  const DropdownMenuItem(value: "nl_NL", child: Text("Dutch")),
  const DropdownMenuItem(value: "da_DK", child: Text("Danish")),
  const DropdownMenuItem(value: "en_US", child: Text("English")),
  const DropdownMenuItem(value: "et_EE", child: Text("Estonian")),
  const DropdownMenuItem(value: "fr_FR", child: Text("French")),
  const DropdownMenuItem(value: "gl_ES", child: Text("Galician")),
  const DropdownMenuItem(value: "de_DE", child: Text("German")),
  const DropdownMenuItem(value: "el_GR", child: Text("Greek")),
  const DropdownMenuItem(value: "he_IL", child: Text("Hebrew")),
  const DropdownMenuItem(value: "hu_HU", child: Text("Hungarian")),
  const DropdownMenuItem(value: "hi_IN", child: Text("Hindi")),
  const DropdownMenuItem(value: "id_ID", child: Text("Indonesian")),
  const DropdownMenuItem(value: "ga_IE", child: Text("Irish")),
  const DropdownMenuItem(value: "it_IT", child: Text("Italian")),
  const DropdownMenuItem(value: "ja_JP", child: Text("Japanese")),
  const DropdownMenuItem(value: "ko_KR", child: Text("Korean")),
  const DropdownMenuItem(value: "ky_KG", child: Text("Kyrgyz")),
  const DropdownMenuItem(value: "lv_LV", child: Text("Latvian")),
  const DropdownMenuItem(value: "lt_LT", child: Text("Lithuanian")),
  const DropdownMenuItem(value: "ms_MY", child: Text("Malay")),
  const DropdownMenuItem(value: "nb_NO", child: Text("Norwegian")),
  const DropdownMenuItem(value: "fa_IR", child: Text("Persian")),
  const DropdownMenuItem(value: "pl_PL", child: Text("Polish")),
  const DropdownMenuItem(value: "pt_PT", child: Text("Portuguese")),
  const DropdownMenuItem(value: "ro_RO", child: Text("Romanian")),
  const DropdownMenuItem(value: "ru_RU", child: Text("Russian")),
  const DropdownMenuItem(value: "sk_SK", child: Text("Slovak")),
  const DropdownMenuItem(value: "sl_SI", child: Text("Slovenian")),
  const DropdownMenuItem(value: "es_ES", child: Text("Spanish")),
  const DropdownMenuItem(value: "sv_SE", child: Text("Swedish")),
  const DropdownMenuItem(value: "tl_PH", child: Text("Tagalog")),
  const DropdownMenuItem(value: "th_TH", child: Text("Thai")),
  const DropdownMenuItem(value: "tr_TR", child: Text("Turkish")),
  const DropdownMenuItem(value: "uk_UA", child: Text("Ukrainian")),
  const DropdownMenuItem(value: "ur_PK", child: Text("Urdu")),
  const DropdownMenuItem(value: "vi_VN", child: Text("Vietnamese")),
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
              Provider.of<LanguageProvider>(
                context,
                listen: false,
              ).setSelectedLanguageInput(selectedLanguageOutput ?? "en_US");
              selectedLanguageInput = selectedLanguageOutput;
              Provider.of<LanguageProvider>(
                context,
                listen: false,
              ).setSelectedLanguageOutput(temp ?? "en_US");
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
