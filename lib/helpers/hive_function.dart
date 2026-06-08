import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveProvider extends ChangeNotifier {
  static final Box historyBox = Hive.box('HistoryBox');
  List<Map<String, dynamic>> getHistory() {
    return historyBox.values
        .map(
          (entry) => {
            'input': entry['input'],
            'output': entry['output'],
            'date': entry['date'],
          },
        )
        .toList();
  }

  Future<void> removeHistoryItem(int index) async {
    await historyBox.deleteAt(index);
    notifyListeners();
  }

  Future<void> clear() async {
    await historyBox.clear();
    notifyListeners();
  }

  Future<void> addToHistory(String input, String output) async {
    await historyBox.add({
      'input': input,
      'output': output,
      'date': DateTime.now(),
    });
    notifyListeners();
  }
}
