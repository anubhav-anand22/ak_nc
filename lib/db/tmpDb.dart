import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'tmpDb.g.dart';

class TodoItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 6, max: 32)();
  TextColumn get content => text().named('body')();
  DateTimeColumn get createdAt => dateTime().nullable()();
}

class ImgList extends Table {
  TextColumn get chapUrl => text()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {chapUrl};
}

@DriftDatabase(tables: [TodoItems, ImgList])
class TmpDatabase extends _$TmpDatabase {
  // After generating code, this class needs to define a `schemaVersion` getter
  // and a constructor telling drift where the database should be stored.
  // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
  TmpDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  Future<int> setImgList(String chapUrl, List<String> urlList) async {
    try {
      String urlListStr = jsonEncode(urlList);
      return into(imgList).insertOnConflictUpdate(
        ImgListCompanion(chapUrl: Value(chapUrl), content: Value(urlListStr)),
      );
    } catch (e) {
      print(e);
      return -1;
    }
  }

  Future<List<String>?> getImgList(String chapUrl) async {
    try {
      final imgListObj = await (select(
        imgList,
      )..where((tbl) => tbl.chapUrl.equals(chapUrl))).getSingleOrNull();
      if (imgListObj == null) {
        return null;
      }
      var urlList = jsonDecode(imgListObj.content);
      if (urlList is List && urlList.every((e) => e is String)) {
        List<String> urlListStr = List<String>.from(urlList);
        return urlListStr;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_tmp_database',
      native: const DriftNativeOptions(
        // By default, `driftDatabase` from `package:drift_flutter` stores the
        // database files in `getApplicationDocumentsDirectory()`.
        databaseDirectory: getTemporaryDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  }
}
