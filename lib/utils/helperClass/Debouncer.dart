import 'dart:async';

class Debouncer<T> {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(void Function(T value) action, T value) {
    _timer?.cancel();
    _timer = Timer(delay, () => action(value));
  }

  void dispose() {
    _timer?.cancel();
  }
}
