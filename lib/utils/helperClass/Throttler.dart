import 'dart:async';

class Throttle {
  Timer? _timer;
  final Duration _duration;

  /// Creates a throttle instance with the given duration.
  /// 
  /// [duration]: The throttle duration (defaults to 300ms)
  Throttle({Duration duration = const Duration(milliseconds: 300)}) 
    : _duration = duration;

  /// Runs the given function with throttling.
  /// 
  /// If [run] is called and no subsequent calls are made within [_duration],
  /// the [function] will be executed after [_duration].
  /// If [run] is called again within [_duration], the previous call is canceled
  /// and a new timer is started.
  void run(void Function() function) {
    // Cancel any pending execution
    _timer?.cancel();
    
    // Schedule new execution
    _timer = Timer(_duration, function);
  }

  /// Cancels any pending throttled execution.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Dispose the throttle instance.
  /// Cancels any pending timers and cleans up resources.
  void dispose() {
    cancel();
  }
}


// import 'dart:async';
// import 'dart:ui';

// class Throttler {
//   final Duration delay;

//   // Each key has its own timer and action
//   final Map<Object, Timer> _timers = {};
//   final Map<Object, VoidCallback> _lastActions = {};

//   Throttler({required this.delay});

//   void call(Object key, VoidCallback action) {
//     _lastActions[key] = action;

//     // Cancel existing timer for the key
//     _timers[key]?.cancel();

//     // Restart timer for the key
//     _timers[key] = Timer(delay, () {
//       _lastActions[key]?.call();
//       _lastActions.remove(key);
//       _timers.remove(key);
//     });
//   }

//   void cancel(Object key) {
//     _timers[key]?.cancel();
//     _timers.remove(key);
//     _lastActions.remove(key);
//   }

//   void dispose() {
//     _timers.values.forEach((t) => t.cancel());
//     _timers.clear();
//     _lastActions.clear();
//   }
// }


// // import 'dart:async';
// // import 'dart:ui';

// // class Throttler {
// //   final Duration delay;
// //   Timer? _timer;
// //   VoidCallback? _lastAction;

// //   Throttler({required this.delay});

// //   void call(VoidCallback action) {
// //     _lastAction = action;
    
// //     // Cancel any existing timer
// //     _timer?.cancel();

// //     // Restart timer
// //     _timer = Timer(delay, () {
// //       _lastAction?.call();
// //       _lastAction = null;
// //       _timer = null;
// //     });
// //   }

// //   void dispose() {
// //     _timer?.cancel();
// //   }
// // }
