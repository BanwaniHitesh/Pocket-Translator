import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveFunction {
  static final Box historyBox = Hive.box('HistoryBox');
  static List<Map<String, dynamic>> getHistory() {
    return historyBox.values
        .map((entry) => {'input': entry['input'], 'output': entry['output']})
        .toList();
  }

  static void addToHistory(String input, String output) {
    historyBox.add({'input': input, 'output': output});
  }
}
