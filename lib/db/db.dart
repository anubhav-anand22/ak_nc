import 'package:ak_nc/db/mainDb.dart';
import 'package:ak_nc/db/tmpDb.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';

class DatabaseProvider {
  static AppDatabase? _appDatabase;
  static TmpDatabase? _tmpDatabase;
  static final logger = PersistentLogger();

  static AppDatabase get appDatabase {
    if (_appDatabase == null) {
      logger.info('🔄 Reinitializing AppDatabase');
      _appDatabase = AppDatabase(); // or await if LazyDatabase
    }
    return _appDatabase!;
  }

  static TmpDatabase get tmpDatabase {
    if (_tmpDatabase == null) {
      logger.info('🔄 Reinitializing TmpDatabase');
      _tmpDatabase = TmpDatabase();
    }
    return _tmpDatabase!;
  }

  static Future<void> closeAll() async {
    await _appDatabase?.close();
    _appDatabase = null;
    await _tmpDatabase?.close();
    _tmpDatabase = null;
  }
}


// import 'package:ak_nc/db/mainDb.dart';
// import 'package:ak_nc/db/tmpDb.dart'; // Assuming you have a separate tmpDb.dart

// class DatabaseProvider {
//   static AppDatabase? _appDatabase;
//   static TmpDatabase? _tmpDatabase;

//   static AppDatabase get appDatabase {
//     _appDatabase ??= AppDatabase();
//     return _appDatabase!;
//   }

//   static TmpDatabase get tmpDatabase {
//     _tmpDatabase ??= TmpDatabase();
//     return _tmpDatabase!;
//   }

//   static Future<void> closeAll() async {
//     await _appDatabase?.close();
//     _appDatabase = null;
//     await _tmpDatabase?.close();
//     _tmpDatabase = null;
//   }
// }
