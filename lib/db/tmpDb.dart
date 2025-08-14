// import 'dart:convert';
// import 'dart:io';

// import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
// import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
// import 'package:drift/drift.dart';
// import 'package:drift_flutter/drift_flutter.dart';
// import 'package:path_provider/path_provider.dart';

// part 'tmpDb.g.dart';

// class TodoItems extends Table {
//   IntColumn get id => integer().autoIncrement()();
//   TextColumn get title => text().withLength(min: 6, max: 32)();
//   TextColumn get content => text().named('body')();
//   DateTimeColumn get createdAt => dateTime().nullable()();
// }

// class ImgList extends Table {
//   TextColumn get chapUrl => text()();
//   TextColumn get content => text()();

//   @override
//   Set<Column> get primaryKey => {chapUrl};
// }

// class NovelParaList extends Table {
//   TextColumn get chapUrl => text()();
//   TextColumn get content => text()();
//   TextColumn get headerTitle => text()();

//   @override
//   Set<Column> get primaryKey => {chapUrl};
// }

// PersistentLogger? logger;

// @DriftDatabase(tables: [TodoItems, ImgList, NovelParaList])
// class TmpDatabase extends _$TmpDatabase {
//   // After generating code, this class needs to define a `schemaVersion` getter
//   // and a constructor telling drift where the database should be stored.
//   // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
//   TmpDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

//   @override
//   int get schemaVersion => 6;

//   Future<int> setImgList(String chapUrl, List<String> urlList) async {
//     try {
//       String urlListStr = jsonEncode(urlList);
//       return into(imgList).insertOnConflictUpdate(
//         ImgListCompanion(chapUrl: Value(chapUrl), content: Value(urlListStr)),
//       );
//     } catch (e) {
//       logger?.error("DB ERROR", e);
//       return -1;
//     }
//   }

//   Future<List<String>?> getImgList(String chapUrl) async {
//     try {
//       final imgListObj = await (select(
//         imgList,
//       )..where((tbl) => tbl.chapUrl.equals(chapUrl))).getSingleOrNull();
//       if (imgListObj == null) {
//         return null;
//       }
//       var urlList = jsonDecode(imgListObj.content);
//       if (urlList is List && urlList.every((e) => e is String)) {
//         List<String> urlListStr = List<String>.from(urlList);
//         return urlListStr;
//       } else {
//         return null;
//       }
//     } catch (e) {
//       logger?.error("DB ERROR", e);
//       return null;
//     }
//   }

//   Future<int> setNovelParaList(
//     String chapUrl,
//     List<String> paraList,
//     String headerTitle,
//   ) async {
//     try {
//       String paraListStr = jsonEncode(paraList);
//       return into(novelParaList).insertOnConflictUpdate(
//         NovelParaListCompanion(
//           chapUrl: Value(chapUrl),
//           content: Value(paraListStr),
//           headerTitle: Value(headerTitle),
//         ),
//       );
//     } catch (e) {
//       logger?.error("DB ERROR", e);
//       return -1;
//     }
//   }

//   Future<(String?, List<String>?)> getNovelParaList(String chapUrl) async {
//     try {
//       final paraListObj = await (select(
//         novelParaList,
//       )..where((tbl) => tbl.chapUrl.equals(chapUrl))).getSingleOrNull();
//       if (paraListObj == null) {
//         return (null, null);
//       }
//       var paraList = jsonDecode(paraListObj.content);
//       if (paraList is List && paraList.every((e) => e is String)) {
//         List<String> urlListStr = List<String>.from(paraList);
//         return (paraListObj.headerTitle, urlListStr);
//       } else {
//         return (null, null);
//       }
//     } catch (e) {
//       logger?.error("DB ERROR", e);
//       return (null, null);
//     }
//   }

//   Future<void> clearCache() async {
//     final baseDir = await getApplicationDocumentsDirectory();
//     final imgDirPath = '${baseDir.path}/imgFolder';
//     final imgDir = Directory(imgDirPath);
//     await transaction(() async {
//       // final list = (await select(imgList)..where((e) => e.chapUrl.isInQuery(select)));
//       // final list = (await select(imgList).get());
//       // for (var imgObj in list) {
//       //   var urlList = jsonDecode(imgObj.content);
//       //   if (urlList is List && urlList.every((e) => e is String)) {
//       //     List<String> urlListStr = List<String>.from(urlList);
//       //     for (var imgUrl in urlListStr) {
//       //       final filename = getFilteredFileName(imgUrl);
//       //       final filePath = '${imgDir.path}/$filename';
//       //       final file = File(filePath);
//       //       if ((await file.exists())) {
//       //         await file.delete();
//       //       }
//       //     }
//       //   }
//       // }
//       await customStatement('''
//         DELETE FROM img_list
//         WHERE chap_url IN (
//           SELECT chap_url FROM chap_table
//           WHERE is_downloaded = 0
//         )
//       ''');
//       // await delete(imgList).go();
//       await customStatement('''
//         DELETE FROM novel_para_list
//         WHERE chap_url IN (
//           SELECT chap_url FROM chap_table
//           WHERE is_downloaded = 0
//         )
//       ''');
//       // await delete(novelParaList).go();
//     });
//   }

//   Future<void> clearDb() async {
//     await transaction(() async {
//       await delete(imgList).go();
//       await delete(novelParaList).go();
//     });
//   }

//   @override
//   MigrationStrategy get migration => MigrationStrategy(
//     onUpgrade: (migrator, from, to) async {
//       // This deletes all old data — good for dev only
//       // await migrator.deleteTable(nctablename); // optional
//       await migrator.createAll();
//       if (from == 6) {
//         await migrator.addColumn(novelParaList, novelParaList.headerTitle);
//       }
//     },
//   );

//   static QueryExecutor _openConnection() {
//     PersistentLogger.create(debugMode: true).then((l) {
//       logger = l;
//     });
//     return driftDatabase(
//       name: 'my_tmp_database',
//       native: const DriftNativeOptions(
//         // By default, `driftDatabase` from `package:drift_flutter` stores the
//         // database files in `getApplicationDocumentsDirectory()`.
//         databaseDirectory: getApplicationSupportDirectory,
//         // databaseDirectory: getTemporaryDirectory,
//       ),
//       // If you need web support, see https://drift.simonbinder.eu/platforms/web/
//     );
//   }
// }
