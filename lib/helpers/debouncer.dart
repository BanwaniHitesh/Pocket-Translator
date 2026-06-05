import 'dart:async';

class Debouncer {
  final int milliSeconds;
  Timer? _timer;
  Debouncer({this.milliSeconds = 500});

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliSeconds), action);
  }
}
