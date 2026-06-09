import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pocket_translator/helpers/debouncer.dart';
import 'package:pocket_translator/providers/dark_theme.dart';
import 'package:pocket_translator/services/translate.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/providers/language_provider.dart';

Map<TranslateLanguage, String> newLanguageMap = {
  TranslateLanguage.albanian: "sq_AL",
  TranslateLanguage.arabic: "ar_SA",
  TranslateLanguage.bengali: "bn_BD",
  TranslateLanguage.bulgarian: "bg_BG",
  TranslateLanguage.catalan: "ca_ES",
  TranslateLanguage.chinese: "zh_CN",
  TranslateLanguage.czech: "cs_CZ",
  TranslateLanguage.dutch: "nl_NL",
  TranslateLanguage.danish: "da_DK",
  TranslateLanguage.english: "en_US",
  TranslateLanguage.estonian: "et_EE",
  TranslateLanguage.french: "fr_FR",
  TranslateLanguage.galician: "gl_ES",
  TranslateLanguage.german: "de_DE",
  TranslateLanguage.greek: "el_GR",
  TranslateLanguage.hebrew: "he_IL",
  TranslateLanguage.hungarian: "hu_HU",
  TranslateLanguage.hindi: "hi_IN",
  TranslateLanguage.indonesian: "id_ID",
  TranslateLanguage.irish: "ga_IE",
  TranslateLanguage.italian: "it_IT",
  TranslateLanguage.japanese: "ja_JP",
  TranslateLanguage.korean: "ko_KR",
  TranslateLanguage.latvian: "lv_LV",
  TranslateLanguage.lithuanian: "lt_LT",
  TranslateLanguage.malay: "ms_MY",
  TranslateLanguage.norwegian: "nb_NO",
  TranslateLanguage.persian: "fa_IR",
  TranslateLanguage.polish: "pl_PL",
  TranslateLanguage.portuguese: "pt_PT",
  TranslateLanguage.romanian: "ro_RO",
  TranslateLanguage.russian: "ru_RU",
  TranslateLanguage.slovak: "sk_SK",
  TranslateLanguage.slovenian: "sl_SI",
  TranslateLanguage.spanish: "es_ES",
  TranslateLanguage.swedish: "sv_SE",
  TranslateLanguage.tagalog: "tl_PH",
  TranslateLanguage.thai: "th_TH",
  TranslateLanguage.turkish: "tr_TR",
  TranslateLanguage.ukrainian: "uk_UA",
  TranslateLanguage.urdu: "ur_PK",
  TranslateLanguage.vietnamese: "vi_VN",
};

class MyDropDownMenu extends StatefulWidget {
  const MyDropDownMenu({
    super.key,
    required this.inputFocusNode,
    required this.inputController,
    required this.outputController,
    required this.buildContext,
  });
  final FocusNode inputFocusNode;
  final BuildContext buildContext;
  final TextEditingController inputController;
  final TextEditingController outputController;

  @override
  State<MyDropDownMenu> createState() => _MyDropDownMenuState();
}

class _MyDropDownMenuState extends State<MyDropDownMenu> {
  TranslateLanguage? selectedLanguageInput = TranslateLanguage.english;
  TranslateLanguage? selectedLanguageOutput = TranslateLanguage.spanish;
  Debouncer debouncer = Debouncer(milliSeconds: 500);
  String lastValue = "";
  NewTranslationService translationService = NewTranslationService();

  void translateAutomatically() {
    debouncer.run(() {
      if (widget.inputController.text.isNotEmpty) {
        translationService.translate(
          widget.inputController.text,
          context.read<LanguageProvider>().selectedLanguageInput,
          context.read<LanguageProvider>().selectedLanguageOutput,
          widget.buildContext,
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
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FittedBox(
        fit: BoxFit.contain,
        child: Container(
          padding: EdgeInsets.fromLTRB(8.0, 0, 8.0, 0),
          decoration: BoxDecoration(
            border: Border.all(
              width: 2,
              color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                  ? Colors.white
                  : Color(0xFFEF6352),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DropdownButton(
                dropdownColor:
                    context.watch<DarkThemeProvider>().isDarkModeEnabled
                    ? Colors.grey[850]
                    : Colors.white,
                items: newLanguageMap.entries
                    .map(
                      (entry) => DropdownMenuItem<TranslateLanguage>(
                        value: entry.key,
                        child: Text(
                          (entry.key.toString().split(
                                ".",
                              )[1])[0].toUpperCase() +
                              (entry.key.toString().split(".")[1]).substring(1),
                          style: TextStyle(
                            color:
                                context
                                    .watch<DarkThemeProvider>()
                                    .isDarkModeEnabled
                                ? Colors.white
                                : Color(0xFFEF6352),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLanguageInput = value;
                  });
                  context.read<LanguageProvider>().setSelectedLanguageInput(
                    value ?? TranslateLanguage.english,
                  );
                  translateAutomatically();
                },
                value: selectedLanguageInput,
              ),
              SizedBox(width: 20),
              InkWell(
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  child: ImageIcon(
                    AssetImage("assets/icons/swap_icon.png"),
                    size: 30,
                    color: context.watch<DarkThemeProvider>().isDarkModeEnabled
                        ? Colors.white
                        : Color(0xFFEF6352),
                  ),
                ),
                onTap: () {
                  setState(() {
                    TranslateLanguage? temp = selectedLanguageInput;
                    context.read<LanguageProvider>().setSelectedLanguageInput(
                      selectedLanguageInput ?? TranslateLanguage.english,
                    );
                    selectedLanguageInput = selectedLanguageOutput;
                    context.read<LanguageProvider>().setSelectedLanguageOutput(
                      temp ?? TranslateLanguage.spanish,
                    );
                    selectedLanguageOutput = temp;
                  });
                },
              ),
              SizedBox(width: 20),
              DropdownButton(
                dropdownColor:
                    context.watch<DarkThemeProvider>().isDarkModeEnabled
                    ? Colors.grey[850]
                    : Colors.white,
                items: newLanguageMap.entries
                    .map(
                      (entry) => DropdownMenuItem<TranslateLanguage>(
                        value: entry.key,
                        child: Text(
                          (entry.key.toString().split(
                                ".",
                              )[1])[0].toUpperCase() +
                              (entry.key.toString().split(".")[1]).substring(1),
                          style: TextStyle(
                            color:
                                context
                                    .watch<DarkThemeProvider>()
                                    .isDarkModeEnabled
                                ? Colors.white
                                : Color(0xFFEF6352),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLanguageOutput = value;
                  });
                  context.read<LanguageProvider>().setSelectedLanguageOutput(
                    value ?? TranslateLanguage.spanish,
                  );
                  translateAutomatically();
                },
                value: selectedLanguageOutput,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
