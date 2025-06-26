import 'package:ak_nc/db/mainDb.dart';
import 'package:ak_nc/db/tmpDb.dart'; // Assuming you have a separate tmpDb.dart

class DatabaseProvider {
  static AppDatabase? _appDatabase;
  static TmpDatabase? _tmpDatabase;

  static AppDatabase get appDatabase {
    _appDatabase ??= AppDatabase();
    return _appDatabase!;
  }

  static TmpDatabase get tmpDatabase {
    _tmpDatabase ??= TmpDatabase();
    return _tmpDatabase!;
  }

  static Future<void> closeAll() async {
    await _appDatabase?.close();
    await _tmpDatabase?.close();
  }
}
