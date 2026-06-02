import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/helpers/language_provider.dart';

Map<String, String> languageMap = {
  "sq_AL": "Albanian",
  "ar_SA": "Arabic",
  "az_AZ": "Azerbaijani",
  "eu_EU": "Basque",
  "bn_BD": "Bengali",
  "bg_BG": "Bulgarian",
  "ca_ES": "Catalan",
  "zh_CN": "Chinese",
  "cs_CZ": "Czech",
  "nl_NL": "Dutch",
  "da_DK": "Danish",
  "en_US": "English",
  "et_EE": "Estonian",
  "fr_FR": "French",
  "gl_ES": "Galician",
  "de_DE": "German",
  "el_GR": "Greek",
  "he_IL": "Hebrew",
  "hu_HU": "Hungarian",
  "hi_IN": "Hindi",
  "id_ID": "Indonesian",
  "ga_IE": "Irish",
  "it_IT": "Italian",
  "ja_JP": "Japanese",
  "ko_KR": "Korean",
  "ky_KG": "Kyrgyz",
  "lv_LV": "Latvian",
  "lt_LT": "Lithuanian",
  "ms_MY": "Malay",
  "nb_NO": "Norwegian",
  "fa_IR": "Persian",
  "pl_PL": "Polish",
  "pt_PT": "Portuguese",
  "ro_RO": "Romanian",
  "ru_RU": "Russian",
  "sk_SK": "Slovak",
  "sl_SI": "Slovenian",
  "es_ES": "Spanish",
  "sv_SE": "Swedish",
  "tl_PH": "Tagalog",
  "th_TH": "Thai",
  "tr_TR": "Turkish",
  "uk_UA": "Ukrainian",
  "ur_PK": "Urdu",
  "vi_VN": "Vietnamese",
};

class MyDropDownMenu extends StatefulWidget {
  const MyDropDownMenu({
    super.key,
    required this.inputFocusNode,
    required this.isDarkModeEnabled,
  });
  final bool isDarkModeEnabled;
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
          dropdownColor: widget.isDarkModeEnabled
              ? Colors.grey[850]
              : Colors.white,
          style: TextStyle(
            color: widget.isDarkModeEnabled ? Colors.white : Colors.black,
          ),
          items: languageMap.entries
              .map(
                (entry) => DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              )
              .toList(),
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
          child: Icon(
            Icons.compare_arrows_rounded,
            size: 30,
            color: widget.isDarkModeEnabled ? Colors.white : Colors.black,
          ),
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
          dropdownColor: widget.isDarkModeEnabled
              ? Colors.grey[850]
              : Colors.white,
          style: TextStyle(
            color: widget.isDarkModeEnabled ? Colors.white : Colors.black,
          ),
          items: languageMap.entries
              .map(
                (entry) => DropdownMenuItem(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      color: widget.isDarkModeEnabled
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
              )
              .toList(),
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
