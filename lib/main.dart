import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocket_translator/screens/home_screen.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('HistoryBox');
  await Hive.openBox('DarkModeBox');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: ApiScreen());
  }
}

class ApiScreen extends StatefulWidget {
  const ApiScreen({super.key});

  @override
  State<ApiScreen> createState() => _ApiScreenState();
}

class _ApiScreenState extends State<ApiScreen> {
  // ignore: non_constant_identifier_names
  final TextEditingController api_controller = TextEditingController();
  // Future<bool> internetConnected = hasInternetConnection();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Pocket Translator"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: api_controller,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Enter Api with /translate at the end",
            ),
          ),
          const SizedBox(height: 20),
          // InternetConnectionChecker(
          //   child: Text("Checking internet connection..."),
          // ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            ),
            child: const Text("Submit"),
            onPressed: () async {
              if (api_controller.text.isEmpty) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter a valid API endpoint."),
                    ),
                  );
                  return;
                }
              }
              try {
                await http.post(
                  Uri.parse(api_controller.text),
                  headers: {'Content-Type': 'application/json'},
                  body:
                      '{"q": "Hello", "source": "en", "target": "en", "format": "text"}',
                );
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          HomeScreen(api: api_controller.text),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter a valid API endpoint."),
                    ),
                  );
                  return;
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
