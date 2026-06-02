import 'package:flutter/material.dart';
import 'package:pocket_translator/layouts/portrait.dart';
import 'package:pocket_translator/layouts/landscape.dart';
import 'package:pocket_translator/helpers/hive_function.dart';
import 'package:pocket_translator/helpers/language_provider.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:pocket_translator/helpers/dark_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});
  final String api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
  bool darkTheme = false;

  @override
  Widget build(BuildContext buildContext) {
    Size size = MediaQuery.of(buildContext).size;
    Orientation orientation = MediaQuery.of(buildContext).orientation;
    return ChangeNotifierProvider<HiveProvider>(
      create: (_) => HiveProvider(),
      builder: (context, child) {
        return ChangeNotifierProvider<DarkThemeProvider>(
          create: (_) => DarkThemeProvider(),
          builder: (context, child) {
            darkTheme = Provider.of<DarkThemeProvider>(
              context,
            ).isDarkModeEnabled;
            return Scaffold(
              backgroundColor: darkTheme ? Colors.grey[900] : Colors.white,
              drawer: Drawer(
                backgroundColor: darkTheme ? Colors.grey[850] : Colors.white,
                child: SafeArea(
                  child: Consumer<HiveProvider>(
                    builder: (context, hiveProvider, child) {
                      return ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: BoxBorder.fromLTRB(
                                bottom: BorderSide(
                                  color: darkTheme
                                      ? Colors.white.withValues(alpha: 0.5)
                                      : Colors.black.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'DarkTheme',
                                  style: TextStyle(
                                    color: darkTheme
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Switch(
                                  padding: const EdgeInsets.only(right: 20),
                                  activeThumbColor: Colors.green[400],
                                  value: darkTheme,
                                  onChanged: (value) {
                                    setState(() {
                                      Provider.of<DarkThemeProvider>(
                                        context,
                                        listen: false,
                                      ).toggleDarkMode();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: BoxBorder.fromLTRB(
                                bottom: BorderSide(
                                  color: darkTheme
                                      ? Colors.white.withValues(alpha: 0.5)
                                      : Colors.black.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "Api:",
                                  style: TextStyle(
                                    color: darkTheme
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '"${widget.api}"',
                                  style: TextStyle(color: Colors.blue),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: BoxBorder.fromLTRB(
                                bottom: BorderSide(
                                  color: darkTheme
                                      ? Colors.white.withValues(alpha: 0.5)
                                      : Colors.black.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                            child: Text(
                              "History",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: darkTheme ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: hiveProvider.getHistory().length,
                            itemBuilder: (context, index) {
                              final historyItem = hiveProvider
                                  .getHistory()[index];
                              return Dismissible(
                                onDismissed: (direction) =>
                                    hiveProvider.removeHistoryItem(index),
                                background: Container(
                                  color: Colors.red[400],
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                key: UniqueKey(),
                                direction: DismissDirection.endToStart,
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                      color: darkTheme
                                          ? Colors.white.withValues(alpha: 0.5)
                                          : Colors.black.withValues(alpha: 0.5),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  tileColor: darkTheme
                                      ? Colors.grey[800]
                                      : Colors.grey[200],
                                  title: Text(
                                    historyItem['input'],
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: darkTheme
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  subtitle: Text(
                                    historyItem['output'],
                                    style: TextStyle(
                                      color: darkTheme
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  onTap: () {
                                    _inputController.text =
                                        historyItem['input'];
                                    _outputController.text =
                                        historyItem['output'];
                                    Navigator.pop(context);
                                  },
                                ),
                              );
                            },
                          ),
                          Visibility(
                            visible: hiveProvider.getHistory().isNotEmpty,
                            child: Column(
                              children: [
                                SizedBox(height: 20),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: darkTheme
                                        ? Colors.grey[700]
                                        : Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 40,
                                      vertical: 15,
                                    ),
                                  ),
                                  onPressed: () {
                                    hiveProvider.clear();
                                  },
                                  child: const Text("Clear History"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              appBar: AppBar(
                title: Text("Pocket Translator"),
                backgroundColor: darkTheme ? Colors.grey[850] : Colors.blue,
                foregroundColor: Colors.white,
              ),
              body: ChangeNotifierProvider<LanguageProvider>(
                create: (_) => LanguageProvider(),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      MyDropDownMenu(
                        inputFocusNode: _inputFocusNode,
                        isDarkModeEnabled: darkTheme,
                      ),
                      OrientationBuilder(
                        builder: (orientationContext, _) {
                          return orientation == Orientation.portrait
                              ? PortraitLayout(
                                  isDarkModeEnabled: darkTheme,
                                  api: widget.api,
                                  size: size,
                                  portraitContext: orientationContext,
                                  inputController: _inputController,
                                  outputController: _outputController,
                                  inputFocusNode: _inputFocusNode,
                                  selectedLanguageInput:
                                      Provider.of<LanguageProvider>(
                                        orientationContext,
                                        listen: true,
                                      ).selectedLanguageInput,
                                  selectedLanguageOutput:
                                      Provider.of<LanguageProvider>(
                                        orientationContext,
                                        listen: true,
                                      ).selectedLanguageOutput,
                                )
                              : LandscapeLayout(
                                  isDarkModeEnabled: darkTheme,
                                  api: widget.api,
                                  size: size,
                                  landscapeContext: orientationContext,
                                  inputController: _inputController,
                                  outputController: _outputController,
                                  inputFocusNode: _inputFocusNode,
                                  selectedLanguageInput:
                                      Provider.of<LanguageProvider>(
                                        orientationContext,
                                        listen: true,
                                      ).selectedLanguageInput,
                                  selectedLanguageOutput:
                                      Provider.of<LanguageProvider>(
                                        orientationContext,
                                        listen: true,
                                      ).selectedLanguageOutput,
                                );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
