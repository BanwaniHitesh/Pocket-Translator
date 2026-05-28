import 'package:flutter/material.dart';
import 'package:pocket_translator/layouts/portrait.dart';
import 'package:pocket_translator/layouts/landscape.dart';
import 'package:pocket_translator/helpers/hive_function.dart';
import 'package:pocket_translator/helpers/language_provider.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';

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
        return Scaffold(
          drawer: Drawer(
            child: SafeArea(
              child: Consumer<HiveProvider>(
                builder: (context, hiveProvider, child) {
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          border: BoxBorder.fromLTRB(
                            bottom: BorderSide(
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'DarkTheme',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Switch(
                              value: darkTheme,
                              onChanged: (value) {
                                setState(() {
                                  darkTheme = value;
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
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "Api:",
                              style: TextStyle(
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
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        child: Text(
                          "History",
                          textAlign: TextAlign.center,
                          style: TextStyle(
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
                          final historyItem = hiveProvider.getHistory()[index];
                          return ListTile(
                            title: Text(historyItem['input']),
                            subtitle: Text(historyItem['output']),
                            onTap: () {
                              _inputController.text = historyItem['input'];
                              _outputController.text = historyItem['output'];
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                      ElevatedButton(
                        onPressed: () {
                          hiveProvider.clear();
                        },
                        child: const Text("Clear History"),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          appBar: AppBar(
            title: const Text("Pocket Translator"),
            backgroundColor: const Color.fromARGB(255, 80, 173, 248),
          ),
          body: ChangeNotifierProvider<LanguageProvider>(
            create: (_) => LanguageProvider(),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  MyDropDownMenu(inputFocusNode: _inputFocusNode),
                  OrientationBuilder(
                    builder: (orientationContext, _) {
                      return orientation == Orientation.portrait
                          ? PortraitLayout(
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
  }
}
