import 'package:ak_nc/utils/helperFn/generateRandomString.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:synchronized/synchronized.dart';
import 'dart:isolate';

class SharedList {
  // Private constructor
  SharedList._internal();

  // Single static instance
  static final SharedList _instance = SharedList._internal();

  // Factory constructor to return the same instance
  factory SharedList() => _instance;

  // The actual list
  final List<(String, Function(String))> _list = [];

  // Add string
  void add((String, Function(String)) value) {
    _list.add(value);
  }

  // Remove string
  void remove(String value) {
    _list.removeWhere((a) {
      final (String b, Function(String) _) = a;
      return b == value;
    });
  }

  // Get all strings
  List<(String, dynamic Function(String))> get all => List.unmodifiable(_list);
}


class PersistentLogger {
  late final Logger _logger;
  late final File _logFile;
  final _lock = Lock();

  final Map<Level, String> _levelEmojis = {
    Level.verbose: '🔍',
    Level.debug: '🐛',
    Level.info: '💡',
    Level.warning: '⚠️',
    Level.error: '❌',
    Level.wtf: '👾',
  };

  /// Constructor — pass an optional custom log file path
  PersistentLogger._(this._logFile, this._logger);

  /// Creates a new logger instance (per isolate)
  static Future<PersistentLogger> create({
    bool debugMode = false,
    String? customPath,
  }) async {
    // Ensure isolate messaging is ready if in background isolate
    if (Isolate.current.debugName != null && Isolate.current.debugName != 'main') {
      // Only necessary if calling path_provider in isolate
      try {
        BackgroundIsolateBinaryMessenger.ensureInitialized(
            ServicesBinding.rootIsolateToken!);
      } catch (_) {}
    }

    final directory = customPath != null
        ? Directory(customPath)
        : await getApplicationDocumentsDirectory();

    final logFile = File('${directory.path}/app_logs.log');

    // Log rotation: if file exceeds 5MB, rotate
    if (await logFile.exists()) {
      final size = await logFile.length();
      if (size > 5 * 1024 * 1024) {
        final oldLog = File('${directory.path}/app_logs.old.log');
        if (await oldLog.exists()) await oldLog.delete();
        await logFile.rename(oldLog.path);
        // Create a fresh log file
        await File('${directory.path}/app_logs.log').create();
      }
    }

    final rotatedLogFile = File('${directory.path}/app_logs.log');

    final logger = Logger(
      filter: debugMode ? DevelopmentFilter() : ProductionFilter(),
      printer: _SingleLinePrinter(),
      output: _FileOutput(file: rotatedLogFile),
    );

    // Append start marker
    await rotatedLogFile.writeAsString(
      '=== Logging started at ${DateTime.now()} ===\n',
      mode: FileMode.append,
    );

    return PersistentLogger._(rotatedLogFile, logger);
  }

  // Logging methods
  void verbose(String message) => _logger.t(message);
  void debug(String message) => _logger.d(message);
  void info(String message) => _logger.i(message);
  void warning(String message) => _logger.w(message);
  void error(String message, [dynamic error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
  void wtf(String message) => _logger.f(message);

  Future<List<String>> getLogs() async {
    return await _lock.synchronized(() async {
      if (!await _logFile.exists()) return [];
      return (await _logFile.readAsString())
          .split("<END_OF_LOG_LINE>")
          .reversed
          .toList()
          .sublist(1);
    });
  }

  Future<void> clearLogs() async {
    await _lock.synchronized(() async {
      await _logFile.writeAsString('');
    });
  }

  String addEventListener(Function(String) cb) {
    final id = generateRandomString(20);
    SharedList().add((id, cb));
    return id;
  }

  void removeEventListener(String id) {
    SharedList().remove(id);
  }

  Future<String> get logFilePath async => _logFile.path;
}

class _FileOutput extends LogOutput {
  final File file;
  final Lock _fileLock = Lock();

  _FileOutput({required this.file});

  @override
  void output(OutputEvent event) async {
    await _fileLock.synchronized(() async {
      await file.writeAsString(
        '${event.lines.join('\n')}\n',
        mode: FileMode.append,
      );
    });
  }
}

class _SingleLinePrinter extends LogPrinter {
  final Map<Level, String> _levelEmojis = {
    Level.verbose: '🔍',
    Level.debug: '🐛',
    Level.info: '💡',
    Level.warning: '⚠️',
    Level.error: '❌',
    Level.wtf: '👾',
  };

  @override
  List<String> log(LogEvent event) {
    var emoji = _levelEmojis[event.level] ?? '';
    var time = DateFormat('dd-MM-yy hh:mm:ss:SSS a').format(DateTime.now());

    String message = event.message.toString();
    if (event.error != null) {
      message += ' | ERROR: ${event.error}';
    }

    String? stackTraceStr;
    if (event.stackTrace != null) {
      stackTraceStr = event.stackTrace
          .toString()
          .replaceAll('\n', ' ')
          .replaceAll(RegExp(r'\s+'), ' ');
    }

    var line = [
      emoji,
      "[${event.level.name}]",
      time,
      message,
      if (stackTraceStr != null) '| STACK: $stackTraceStr',
    ].join(' ');

    for(var i in SharedList().all) {
      final (String _, Function(String) cb) = i;
      cb(line);
    }

    print(line);
    return ["$line <END_OF_LOG_LINE>"];
  }
}


// import 'package:intl/intl.dart';
// import 'package:logger/logger.dart';
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';
// import 'package:synchronized/synchronized.dart';

// class PersistentLogger {
//   // Singleton instance
//   static final PersistentLogger _instance = PersistentLogger._internal();

//   // Private constructor
//   PersistentLogger._internal();

//   // Factory constructor to return the same instance
//   factory PersistentLogger() {
//     return _instance;
//   }

//   late Logger _logger;
//   late File _logFile;
//   late int count = 0;
//   late Map<int, Function(String)> addLogListListener = {};
//   final _lock = Lock(); // For thread-safe operations

//   final Map<Level, AnsiColor> _levelColors = {
//     Level.verbose: AnsiColor.fg(AnsiColor.grey(0.5)),
//     Level.debug: AnsiColor.fg(45),
//     Level.info: AnsiColor.fg(12),
//     Level.warning: AnsiColor.fg(214),
//     Level.error: AnsiColor.fg(196),
//     Level.wtf: AnsiColor.fg(199),
//   };

//   // Custom level emojis
//   final Map<Level, String> _levelEmojis = {
//     Level.verbose: '🔍',
//     Level.debug: '🐛',
//     Level.info: '💡',
//     Level.warning: '⚠️',
//     Level.error: '❌',
//     Level.wtf: '👾',
//   };

//   // Initialize the logger
//   Future<void> init({bool debugMode = false}) async {
//     final directory = await getApplicationDocumentsDirectory();
//     _logFile = File('${directory.path}/app_logs.log');

//     _logger = Logger(
//       filter: debugMode ? DevelopmentFilter() : ProductionFilter(),
//       printer: _SingleLinePrinter(
//         levelColors: _levelColors,
//         levelEmojis: _levelEmojis,
//         addLogListListener: addLogListListener,
//       ),
//       // printer: PrettyPrinter(
//       //   methodCount: 0, // Number of method calls to be displayed
//       //   errorMethodCount: 8, // Number of method calls if stacktrace is provided
//       //   // lineLength: 120, // Width of the output
//       //   // colors: true, // Colorful log messages
//       //   printEmojis: true, // Print an emoji for each log message
//       //   // printTime: true, // Should each log print contain a timestamp
//       //   dateTimeFormat: (time) => DateFormat('yyyy-MM-dd HH:mm:ss').format(time),

//       // ),
//       output: _FileOutput(file: _logFile),
//     );

//     // Log initialization message
//     await _lock.synchronized(() async {
//       await _logFile.writeAsString(
//         '=== Logging started at ${DateTime.now()} ===\n',
//         mode: FileMode.append,
//       );
//     });
//   }

//   // Log methods
//   void verbose(String message) => _logger.t(message);
//   void debug(String message) => _logger.d(message);
//   void info(String message) => _logger.i(message);
//   void warning(String message) => _logger.w(message);
//   void error(String message, [dynamic error, StackTrace? stackTrace]) =>
//       _logger.e(message, error: error, stackTrace: stackTrace);
//   void wtf(String message) => _logger.f(message);

//   // Get all logs
//   Future<List<String>> getLogs() async {
//     return await _lock.synchronized(() async {
//       return (await _logFile.readAsString())
//           .split("<END_OF_LOG_LINE>")
//           .reversed
//           .toList()
//           .sublist(1);
//       // return await _logFile.readAsLines();

//       // return await _logFile.readAsString();
//     });
//   }

//   int onLogAdded(Function(String newLog) cb) {
//     int id = count;
//     count = count + 1;
//     addLogListListener[id] = cb;
//     return id;
//   }

//   void removeOnLogAdded(int id) {
//     addLogListListener.remove(id);
//   }

//   // Clear all logs
//   Future<void> clearLogs() async {
//     await _lock.synchronized(() async {
//       await _logFile.writeAsString('');
//     });
//   }

//   // Get the log file path (useful for sharing/log viewing)
//   Future<String> get logFilePath async {
//     return _logFile.path;
//   }
// }

// // Custom FileOutput for logger package
// class _FileOutput extends LogOutput {
//   final File file;

//   _FileOutput({required this.file});

//   @override
//   void output(OutputEvent event) async {
//     final lock = Lock();
//     await lock.synchronized(() async {
//       await file.writeAsString(
//         '${event.lines.join('\n')}\n',
//         mode: FileMode.append,
//       );
//     });
//   }
// }

// class _SingleLinePrinter extends LogPrinter {
//   final Map<Level, AnsiColor> levelColors;
//   final Map<Level, String> levelEmojis;
//   final Map<int, dynamic Function(String)> addLogListListener;

//   _SingleLinePrinter({
//     required this.levelColors,
//     required this.levelEmojis,
//     required this.addLogListListener,
//   });

//   @override
//   List<String> log(LogEvent event) {
//     // return [event.message.toString()];
//     // var color = levelColors[event.level];
//     var emoji = levelEmojis[event.level];
//     var time = DateFormat('dd-MM-yy hh:mm:ss:SSS a').format(DateTime.now());

//     String message = event.message.toString();
//     if (event.error != null) {
//       message += ' | ERROR: ${event.error}';
//     }

//     // Convert stack trace to single line if present
//     String? stackTraceStr;
//     if (event.stackTrace != null) {
//       stackTraceStr = event.stackTrace
//           .toString()
//           .replaceAll('\n', ' ')
//           .replaceAll(RegExp(r'\s+'), ' ');
//     }

//     var line = [
//       emoji,
//       "[${event.level.name}]",
//       time,
//       '<SPL>',
//       message,
//       if (stackTraceStr != null) '| STACK: $stackTraceStr',
//     ].join(' ');

//     print(line);

//     for (var ent in addLogListListener.entries) {
//       ent.value(line);
//     }

//     line += " <END_OF_LOG_LINE>";

//     // return [color!(line)];
//     return [line];
//   }
// }
