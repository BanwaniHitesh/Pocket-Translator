import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pocket_translator/helpers/language_provider.dart';
import 'package:pocket_translator/components/drop_down_menu.dart';
import 'package:pocket_translator/layouts/portrait.dart';
import 'package:pocket_translator/layouts/landscape.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocket_translator/helpers/hive_function.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('HistoryBox');
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    Orientation orientation = MediaQuery.of(context).orientation;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        drawer: Drawer(
          child: ValueListenableBuilder(
            valueListenable: Hive.box('HistoryBox').listenable(),
            builder: (context, box, _) {
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(child: Text("History")),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: HiveFunction.getHistory().length,
                    itemBuilder: (context, index) {
                      final historyItem = HiveFunction.getHistory()[index];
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
                ],
              );
            },
          ),
        ),
        appBar: AppBar(
          title: const Text("Pocket Translator"),
          backgroundColor: const Color.fromARGB(255, 80, 173, 248),
        ),
        body: ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider(),
          child: Column(
            children: [
              MyDropDownMenu(inputFocusNode: _inputFocusNode),
              OrientationBuilder(
                builder: (orientationContext, _) {
                  return orientation == Orientation.portrait
                      ? PortraitLayout(
                          size: size,
                          portraitContext: orientationContext,
                          inputController: _inputController,
                          outputController: _outputController,
                          inputFocusNode: _inputFocusNode,
                          selectedLanguageInput: Provider.of<LanguageProvider>(
                            orientationContext,
                            listen: true,
                          ).selectedLanguageInput,
                          selectedLanguageOutput: Provider.of<LanguageProvider>(
                            orientationContext,
                            listen: true,
                          ).selectedLanguageOutput,
                        )
                      : LandscapeLayout(
                          size: size,
                          landscapeContext: orientationContext,
                          inputController: _inputController,
                          outputController: _outputController,
                          inputFocusNode: _inputFocusNode,
                          selectedLanguageInput: Provider.of<LanguageProvider>(
                            orientationContext,
                            listen: true,
                          ).selectedLanguageInput,
                          selectedLanguageOutput: Provider.of<LanguageProvider>(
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
  }
}
