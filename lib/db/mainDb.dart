import 'dart:convert';
import 'dart:io';

import 'package:ak_nc/utils/converter/ListConverter.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/enum/NCStatus.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/ncAndChapCombined.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/nc_obj_chap-num_download-num.dart';
import 'package:ak_nc/utils/models/update_nc_obj.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'mainDb.g.dart';

class TodoItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 6, max: 32)();
  TextColumn get content => text().named('body')();
  DateTimeColumn get createdAt => dateTime().nullable()();
}

class NCTable extends Table {
  TextColumn get NCId => text()();
  TextColumn get NCInfoPageLink => text()();
  TextColumn get thumbnail => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get scrapperId => text()();
  TextColumn get author => text().nullable()();
  TextColumn get tags => text().nullable()();
  TextColumn get lastReadChapId => text().nullable()();
  TextColumn get scrapperNCType => textEnum<MainNCTypes>()();
  TextColumn get status => textEnum<NCStatus>().nullable()();
  BoolColumn get isFav => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get lastReadAt => dateTime()();

  @override
  Set<Column> get primaryKey => {NCId};
}

class ChapTable extends Table {
  TextColumn get NCId => text().customConstraint(
    'NOT NULL REFERENCES n_c_table(n_c_id) ON DELETE CASCADE ON UPDATE CASCADE',
  )();

  TextColumn get chapUrl => text()();
  TextColumn get chapName => text()();
  TextColumn get chapId => text()();
  TextColumn get scrapperId => text()();
  TextColumn get providerName => text().nullable()();
  TextColumn get scrapperNCType => textEnum<MainNCTypes>()();
  IntColumn get chapSortNum => integer()();
  IntColumn get progress => integer().check(progress.isBetweenValues(0, 100))();
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(false))();
  DateTimeColumn get releaseDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {chapId};
}

class UpdateNCTable extends Table {
  IntColumn get position => integer()();
  TextColumn get NCId => text()();
  TextColumn get NCInfoPageLink => text()();
  TextColumn get thumbnail => text()();
  TextColumn get title => text()();
  TextColumn get scrapperId => text()();
  TextColumn get scrapperNCType => textEnum<MainNCTypes>()();
  TextColumn get newChapList => text().map(
    ListConverter<UpdateChapObj>(
      fromJson: (json) => UpdateChapObj.fromJson(json),
      toJson: (UpdateChapObj value) => value.toJson(),
    ),
  )();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {NCId};
}

class ImgList extends Table {
  TextColumn get chapUrl => text()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {chapUrl};
}

class NovelParaList extends Table {
  TextColumn get chapUrl => text()();
  TextColumn get content => text()();
  TextColumn get headerTitle => text()();

  @override
  Set<Column> get primaryKey => {chapUrl};
}

PersistentLogger? logger;

@DriftDatabase(
  tables: [
    TodoItems,
    ChapTable,
    NCTable,
    UpdateNCTable,
    ImgList,
    NovelParaList,
  ],
)
class AppDatabase extends _$AppDatabase {
  // After generating code, this class needs to define a `schemaVersion` getter
  // and a constructor telling drift where the database should be stored.
  // These are described in the getting started guide: https://drift.simonbinder.eu/setup/
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 6;

  // --------------------------------[NC START]--------------------------------------------------

  Future<int> insertNC(NCObj ncObj) {
    return into(nCTable).insertOnConflictUpdate(
      NCTableCompanion(
        NCId: Value(ncObj.NCId),
        NCInfoPageLink: Value(ncObj.NCInfoPageLink),
        thumbnail: Value(ncObj.thumbnail),
        title: Value(ncObj.title),
        description: Value(ncObj.description),
        scrapperId: Value(ncObj.scrapperId),
        author: Value(ncObj.author),
        tags: Value(ncObj.tags),
        status: Value(ncObj.status),
        scrapperNCType: Value(ncObj.scrapperNCType),
        lastReadChapId: Value(ncObj.lastReadChapId),
        createdAt: Value(ncObj.createdAt),
        updatedAt: Value(ncObj.updatedAt),
        lastReadAt: Value(ncObj.lastReadAt),
        isFav: Value(ncObj.isFav),
      ),
    );
  }

  Future<void> insertNCList(List<NCObj> list) async {
    final ncList = list.map((ncObj) {
      return NCTableCompanion(
        NCId: Value(ncObj.NCId),
        NCInfoPageLink: Value(ncObj.NCInfoPageLink),
        thumbnail: Value(ncObj.thumbnail),
        title: Value(ncObj.title),
        description: Value(ncObj.description),
        scrapperId: Value(ncObj.scrapperId),
        author: Value(ncObj.author),
        tags: Value(ncObj.tags),
        status: Value(ncObj.status),
        scrapperNCType: Value(ncObj.scrapperNCType),
        lastReadChapId: Value(ncObj.lastReadChapId),
        createdAt: Value(ncObj.createdAt),
        updatedAt: Value(ncObj.updatedAt),
        lastReadAt: Value(ncObj.lastReadAt),
        isFav: Value(ncObj.isFav),
      );
    }).toList();

    await batch((batch) {
      batch.insertAllOnConflictUpdate(nCTable, ncList);
    });
  }

  Future<List<NCObj>> getNCList({bool? isOnlyFav}) async {
    var query = select(nCTable);

    if (isOnlyFav ?? false) {
      query = query..where((e) => e.isFav.equals(true));
    }

    final rows = await query.get();
    return rows.map((ncTableObj) {
      return NCObj(
        NCId: (ncTableObj.NCId),
        NCInfoPageLink: (ncTableObj.NCInfoPageLink),
        thumbnail: (ncTableObj.thumbnail),
        title: (ncTableObj.title),
        description: (ncTableObj.description),
        scrapperId: (ncTableObj.scrapperId),
        author: (ncTableObj.author),
        tags: (ncTableObj.tags),
        scrapperNCType: (ncTableObj.scrapperNCType),
        status: (ncTableObj.status),
        lastReadChapId: (ncTableObj.lastReadChapId),
        createdAt: (ncTableObj.createdAt),
        updatedAt: (ncTableObj.updatedAt),
        lastReadAt: (ncTableObj.lastReadAt),
        isFav: (ncTableObj.isFav),
      );
    }).toList();
  }

  Future<List<NCObjChapNumDownloadNum>> getNCListWithChapAndDownloadNum({
    bool? isOnlyFav,
  }) async {
    final result = await customSelect(
      '''
  SELECT n.*, 
         COUNT(c.chap_id) AS chapNum, 
         SUM(CASE WHEN c.is_downloaded THEN 1 ELSE 0 END) AS downloadNum,
         SUM(CASE WHEN c.progress < 95 THEN 1 ELSE 0 END) AS yetToReadChapNum
  FROM n_c_table n
  LEFT JOIN chap_table c ON n.n_c_id = c.n_c_id
  ${isOnlyFav ?? false ? "WHERE n.is_fav = 1" : ""}
  GROUP BY n.n_c_id
  ''',
      readsFrom: {nCTable, chapTable},
    ).get();

    final ncList = result.map((row) {
      // for(var i in row.data.entries) {
      //   print(i.key);
      //   // print(i.value);

      // }
      // Read column values manually
      final ncObj = NCObj(
        NCId: row.read<String>('n_c_id'),
        NCInfoPageLink: row.read<String>('n_c_info_page_link'),
        thumbnail: row.read<String>('thumbnail'),
        title: row.read<String>('title'),
        description: row.read<String>('description'),
        scrapperId: row.read<String>('scrapper_id'),
        author: row.read<String?>('author'),
        tags: row.read<String?>('tags'),
        scrapperNCType: MainNCTypes.values.byName(
          row.read<String>('scrapper_n_c_type'),
        ),
        status: row.read<String?>('status') != null
            ? NCStatus.values.byName(row.read<String>('status'))
            : null,
        lastReadChapId: row.read<String?>('last_read_chap_id'),
        createdAt: row.read<DateTime>('created_at'),
        updatedAt: row.read<DateTime>('updated_at'),
        lastReadAt: row.read<DateTime>('last_read_at'),
        isFav: row.read<bool>('is_fav'),
      );

      return NCObjChapNumDownloadNum(
        chapNum: row.read<int?>('chapNum') ?? 0,
        downloadChapNum: row.read<int?>('downloadNum') ?? 0,
        yetToReadChapNum: row.read<int?>('yetToReadChapNum') ?? 0,
        ncObj: ncObj,
      );
    }).toList();

    return ncList;
  }

  Future<NCObj?> getNC(String NCId) async {
    try {
      final ncTableObj =
          await (select(nCTable)
                ..where((tbl) => tbl.NCId.equals(NCId))
                ..limit(1))
              .getSingleOrNull();
      if (ncTableObj == null) {
        return null;
      }
      return NCObj(
        NCId: ncTableObj.NCId,
        NCInfoPageLink: ncTableObj.NCInfoPageLink,
        thumbnail: ncTableObj.thumbnail,
        title: ncTableObj.title,
        description: ncTableObj.description,
        scrapperId: ncTableObj.scrapperId,
        author: (ncTableObj.author),
        tags: (ncTableObj.tags),
        scrapperNCType: ncTableObj.scrapperNCType,
        status: (ncTableObj.status),
        lastReadChapId: ncTableObj.lastReadChapId,
        createdAt: ncTableObj.createdAt,
        updatedAt: ncTableObj.updatedAt,
        lastReadAt: ncTableObj.lastReadAt,
        isFav: ncTableObj.isFav,
      );
    } catch (e) {
      logger?.error("DB ERROR", e);
      return null;
    }
  }

  Future<bool> getIsNCFav(String NCId) async {
    try {
      final ncTableObj =
          await (select(nCTable)
                ..where((tbl) => tbl.NCId.equals(NCId))
                ..limit(1))
              .getSingleOrNull();
      return ncTableObj?.isFav ?? false;
    } catch (e) {
      logger?.error("DB ERROR", e);
      return false;
    }
  }

  Future<bool> getIsNCFavByLink(String link) async {
    try {
      final ncTableObj =
          await (select(nCTable)
                ..where((tbl) => tbl.NCInfoPageLink.equals(link))
                ..limit(1))
              .getSingleOrNull();
      return ncTableObj?.isFav ?? false;
    } catch (e) {
      logger?.error("DB ERROR", e);
      return false;
    }
  }

  Future<int> setNCFav(String NCId, bool val) async {
    try {
      return await (update(nCTable)..where((tbl) => tbl.NCId.equals(NCId)))
          .write(NCTableCompanion(isFav: Value(val)));
    } catch (e) {
      logger?.error("DB ERROR", e);
      return -1;
    }
  }

  // --------------------------------[NC END]----------------------------------------------------

  // --------------------------------[HISTORY START]--------------------------------------------------

  Future<void> setNCHistory(
    String NCId,
    String? lastReadChapId,
    int? chapProgress,
  ) async {
    DateTime currentTime = DateTime.now();

    final ncObj =
        await (select(nCTable)
              ..where((tbl) => tbl.NCId.equals(NCId))
              ..limit(1))
            .getSingleOrNull();

    await (update(nCTable)..where((tbl) => tbl.NCId.equals(NCId))).write(
      NCTableCompanion(
        lastReadChapId: Value(lastReadChapId ?? ncObj?.lastReadChapId),
        lastReadAt: Value(currentTime),
      ),
    );

    if (chapProgress != null && lastReadChapId != null) {
      await (update(chapTable)
            ..where((tbl) => tbl.chapId.equals(lastReadChapId)))
          .write(ChapTableCompanion(progress: Value(chapProgress)));
    }
  }

  Future<int?> getChapProgress(String chapId) async {
    final chapObj =
        await (select(chapTable)
              ..where((e) => e.chapId.equals(chapId))
              ..limit(1))
            .getSingleOrNull();
    return chapObj?.progress;
  }

  Future<Ncandchapcombined> getNCHistory(String NCId) async {
    final ncTableObj =
        await (select(nCTable)
              ..where((tbl) => tbl.NCId.equals(NCId))
              ..limit(1))
            .getSingleOrNull();

    if (ncTableObj == null) {
      return Ncandchapcombined(null, null);
    }

    String? chapId = ncTableObj.lastReadChapId;

    ChapTableData? chapTableObj;

    if (chapId != null) {
      chapTableObj =
          await (select(chapTable)
                ..where((tbl) => tbl.chapId.equals(chapId))
                ..limit(1))
              .getSingleOrNull();
    }

    return Ncandchapcombined(
      NCObj(
        NCId: ncTableObj.NCId,
        NCInfoPageLink: ncTableObj.NCInfoPageLink,
        thumbnail: ncTableObj.thumbnail,
        title: ncTableObj.title,
        description: ncTableObj.description,
        scrapperId: ncTableObj.scrapperId,
        author: (ncTableObj.author),
        tags: (ncTableObj.tags),
        scrapperNCType: ncTableObj.scrapperNCType,
        status: (ncTableObj.status),
        lastReadChapId: ncTableObj.lastReadChapId,
        createdAt: ncTableObj.createdAt,
        updatedAt: ncTableObj.updatedAt,
        lastReadAt: ncTableObj.lastReadAt,
        isFav: ncTableObj.isFav,
      ),
      chapTableObj == null
          ? null
          : ChapterObj(
              NCId: chapTableObj.NCId,
              chapUrl: chapTableObj.chapUrl,
              chapName: chapTableObj.chapName,
              chapId: chapTableObj.chapId,
              scrapperId: chapTableObj.scrapperId,
              providerName: chapTableObj.providerName,
              scrapperNCType: chapTableObj.scrapperNCType,
              chapSortNum: chapTableObj.chapSortNum,
              progress: chapTableObj.progress,
              isDownloaded: chapTableObj.isDownloaded,
              releaseDate: chapTableObj.releaseDate,
            ),
    );
  }

  Future<List<Ncandchapcombined>> getNCHistoryList() async {
    final ncTableObjList = await (select(nCTable)).get();

    List<Ncandchapcombined> list = [];

    for (var ncTableObj in ncTableObjList) {
      String? chapId = ncTableObj.lastReadChapId;

      ChapTableData? chapTableObj;

      if (chapId != null) {
        chapTableObj =
            await (select(chapTable)
                  ..where((tbl) => tbl.chapId.equals(chapId))
                  ..limit(1))
                .getSingleOrNull();
      }

      list.add(
        Ncandchapcombined(
          NCObj(
            NCId: ncTableObj.NCId,
            NCInfoPageLink: ncTableObj.NCInfoPageLink,
            thumbnail: ncTableObj.thumbnail,
            title: ncTableObj.title,
            description: ncTableObj.description,
            scrapperId: ncTableObj.scrapperId,
            author: (ncTableObj.author),
            tags: (ncTableObj.tags),
            scrapperNCType: ncTableObj.scrapperNCType,
            status: (ncTableObj.status),
            lastReadChapId: ncTableObj.lastReadChapId,
            createdAt: ncTableObj.createdAt,
            updatedAt: ncTableObj.updatedAt,
            lastReadAt: ncTableObj.lastReadAt,
            isFav: ncTableObj.isFav,
          ),
          chapTableObj == null
              ? null
              : ChapterObj(
                  NCId: chapTableObj.NCId,
                  chapUrl: chapTableObj.chapUrl,
                  chapName: chapTableObj.chapName,
                  chapId: chapTableObj.chapId,
                  scrapperId: chapTableObj.scrapperId,
                  providerName: chapTableObj.providerName,
                  scrapperNCType: chapTableObj.scrapperNCType,
                  chapSortNum: chapTableObj.chapSortNum,
                  progress: chapTableObj.progress,
                  isDownloaded: chapTableObj.isDownloaded,
                  releaseDate: chapTableObj.releaseDate,
                ),
        ),
      );
    }

    return list;
  }

  // --------------------------------[HISTORY END]--------------------------------------------------

  // --------------------------------[CHAP START]--------------------------------------------------

  Future<int> insertChapter(ChapterObj chapObj) {
    return into(chapTable).insert(
      ChapTableCompanion(
        NCId: Value(chapObj.NCId),
        chapUrl: Value(chapObj.chapUrl),
        chapName: Value(chapObj.chapName),
        chapId: Value(chapObj.chapId),
        scrapperId: Value(chapObj.scrapperId),
        providerName: Value(chapObj.providerName),
        scrapperNCType: Value(chapObj.scrapperNCType),
        chapSortNum: Value(chapObj.chapSortNum),
        progress: Value(chapObj.progress),
        isDownloaded: Value(chapObj.isDownloaded),
        releaseDate: Value(chapObj.releaseDate),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> insertChapterList(List<ChapterObj> list) async {
    final chapList = list.map((chapObj) {
      return ChapTableCompanion(
        NCId: Value(chapObj.NCId),
        chapUrl: Value(chapObj.chapUrl),
        chapName: Value(chapObj.chapName),
        chapId: Value(chapObj.chapId),
        scrapperId: Value(chapObj.scrapperId),
        providerName: Value(chapObj.providerName),
        scrapperNCType: Value(chapObj.scrapperNCType),
        chapSortNum: Value(chapObj.chapSortNum),
        progress: Value(chapObj.progress),
        isDownloaded: Value(chapObj.isDownloaded),
        releaseDate: Value(chapObj.releaseDate),
      );
    }).toList();

    await batch((batch) {
      batch.insertAll(chapTable, chapList, mode: InsertMode.insertOrIgnore);
    });
  }

  Future<List<ChapterObj>> getChapterList(String NCId) async {
    // final rows = await select(chapTable).get();
    final rows = await (select(
      chapTable,
    )..where((tbl) => tbl.NCId.equals(NCId))).get();
    return rows.map((chapTableObj) {
      return ChapterObj(
        NCId: chapTableObj.NCId,
        chapUrl: chapTableObj.chapUrl,
        chapName: chapTableObj.chapName,
        chapId: chapTableObj.chapId,
        scrapperId: chapTableObj.scrapperId,
        providerName: chapTableObj.providerName,
        scrapperNCType: chapTableObj.scrapperNCType,
        chapSortNum: chapTableObj.chapSortNum,
        progress: chapTableObj.progress,
        isDownloaded: chapTableObj.isDownloaded,
        releaseDate: chapTableObj.releaseDate,
      );
    }).toList();
  }

  Future<List<ChapterObj>> getAllChapterList() async {
    // final rows = await select(chapTable).get();
    final rows = await (select(chapTable)).get();
    return rows.map((chapTableObj) {
      return ChapterObj(
        NCId: chapTableObj.NCId,
        chapUrl: chapTableObj.chapUrl,
        chapName: chapTableObj.chapName,
        chapId: chapTableObj.chapId,
        scrapperId: chapTableObj.scrapperId,
        providerName: chapTableObj.providerName,
        scrapperNCType: chapTableObj.scrapperNCType,
        chapSortNum: chapTableObj.chapSortNum,
        progress: chapTableObj.progress,
        isDownloaded: chapTableObj.isDownloaded,
        releaseDate: chapTableObj.releaseDate,
      );
    }).toList();
  }

  Future<ChapterObj?> getChapter(String chapId) async {
    final chapTableObj =
        await (select(chapTable)
              ..where((tbl) => tbl.chapId.equals(chapId))
              ..limit(1))
            .getSingleOrNull();
    if (chapTableObj == null) {
      return null;
    }
    return ChapterObj(
      NCId: chapTableObj.NCId,
      chapUrl: chapTableObj.chapUrl,
      chapName: chapTableObj.chapName,
      chapId: chapTableObj.chapId,
      scrapperId: chapTableObj.scrapperId,
      providerName: chapTableObj.providerName,
      scrapperNCType: chapTableObj.scrapperNCType,
      chapSortNum: chapTableObj.chapSortNum,
      progress: chapTableObj.progress,
      isDownloaded: chapTableObj.isDownloaded,
      releaseDate: chapTableObj.releaseDate,
    );
  }

  Future<bool> doesCapExists(String chapId) async {
    return (await ((select(chapTable)
                ..where((tbl) => tbl.chapId.equals(chapId)))
              ..limit(1))
            .getSingleOrNull()) !=
        null;
  }

  Future<void> markChaptersAsComplete(List<String> chapIdList) async {
    if (chapIdList.isEmpty) return;

    await (update(chapTable)
          ..where((chapObj) => chapObj.chapId.isIn(chapIdList)))
        .write(ChapTableCompanion(progress: Value(100)));
  }

  Future<void> markChaptersAsUncompleted(List<String> chapIdList) async {
    if (chapIdList.isEmpty) return;

    await (update(chapTable)
          ..where((chapObj) => chapObj.chapId.isIn(chapIdList)))
        .write(ChapTableCompanion(progress: Value(0)));
  }

  Future<void> setChapterDownloadState(String chapId, bool isDownloaded) async {
    await (update(chapTable)..where((chapObj) => chapObj.chapId.equals(chapId)))
        .write(ChapTableCompanion(isDownloaded: Value(isDownloaded)));
  }

  // --------------------------------[CHAP END]--------------------------------------------------

  // --------------------------------[UPDATE NC START]--------------------------------------------------

  Future<UpdateNcObj> insertUpdateNCObj(UpdateNcObj updateNcObj) async {
    final updateNcObjFromDb =
        await (select(updateNCTable)
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.position,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();

    int position = (updateNcObjFromDb?.position ?? 0) + 1;

    await into(updateNCTable).insert(
      UpdateNCTableCompanion(
        NCId: Value(updateNcObj.NCId),
        NCInfoPageLink: Value(updateNcObj.NCInfoPageLink),
        createdAt: Value(updateNcObj.createdAt),
        newChapList: Value(updateNcObj.newChapList),
        scrapperId: Value(updateNcObj.scrapperId),
        scrapperNCType: Value(updateNcObj.scrapperNCType),
        thumbnail: Value(updateNcObj.thumbnail),
        title: Value(updateNcObj.title),
        position: Value(position),
      ),
      mode: InsertMode.insertOrReplace,
    );

    return UpdateNcObj(
      position,
      updateNcObj.NCId,
      updateNcObj.NCInfoPageLink,
      updateNcObj.thumbnail,
      updateNcObj.title,
      updateNcObj.scrapperId,
      updateNcObj.scrapperNCType,
      updateNcObj.newChapList,
      updateNcObj.createdAt,
    );
  }

  // Future<void> insertUpdateNCObjList(List<UpdateNcObj> list) async {
  //   final updateNcObjList = list.map((updateNcObj) {
  //     return UpdateNCTableCompanion(
  //       NCId: Value(updateNcObj.NCId),
  //       NCInfoPageLink: Value(updateNcObj.NCInfoPageLink),
  //       createdAt: Value(updateNcObj.createdAt),
  //       newChapList: Value(updateNcObj.newChapList),
  //       scrapperId: Value(updateNcObj.scrapperId),
  //       scrapperNCType: Value(updateNcObj.scrapperNCType),
  //       thumbnail: Value(updateNcObj.thumbnail),
  //       title: Value(updateNcObj.title),
  //     );
  //   }).toList();

  //   await batch((batch) {
  //     batch.insertAll(
  //       updateNCTable,
  //       updateNcObjList,
  //       mode: InsertMode.insertOrReplace,
  //     );
  //   });
  // }

  Future<List<UpdateNcObj>> getUpdateNCObjList() async {
    // final rows = await select(chapTable).get();
    final rows = await (select(updateNCTable)).get();
    return rows.map((updateNcObj) {
      return UpdateNcObj(
        updateNcObj.position,
        updateNcObj.NCId,
        updateNcObj.NCInfoPageLink,
        updateNcObj.thumbnail,
        updateNcObj.title,
        updateNcObj.scrapperId,
        updateNcObj.scrapperNCType,
        updateNcObj.newChapList,
        updateNcObj.createdAt,
      );
    }).toList();
  }

  Future<UpdateNcObj?> getUpdateNCObj(String NCId) async {
    final updateNcObj =
        await (select(updateNCTable)
              ..where((tbl) => tbl.NCId.equals(NCId))
              ..limit(1))
            .getSingleOrNull();
    if (updateNcObj == null) {
      return null;
    }
    return UpdateNcObj(
      updateNcObj.position,
      updateNcObj.NCId,
      updateNcObj.NCInfoPageLink,
      updateNcObj.thumbnail,
      updateNcObj.title,
      updateNcObj.scrapperId,
      updateNcObj.scrapperNCType,
      updateNcObj.newChapList,
      updateNcObj.createdAt,
    );
  }

  // --------------------------------[UPDATE NC END]--------------------------------------------------

  // --------------------------------[GET IMG START]--------------------------------------------------
  Future<int> setImgList(String chapUrl, List<String> urlList) async {
    try {
      String urlListStr = jsonEncode(urlList);
      return into(imgList).insertOnConflictUpdate(
        ImgListCompanion(chapUrl: Value(chapUrl), content: Value(urlListStr)),
      );
    } catch (e) {
      logger?.error("DB ERROR", e);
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
      logger?.error("DB ERROR", e);
      return null;
    }
  }

  Future<void> deleteImgList(String chapUrl) async {
    await (delete(imgList)..where((tbl) => tbl.chapUrl.equals(chapUrl))).go();
  }
  // --------------------------------[GET IMG END]--------------------------------------------------

  // --------------------------------[GET NOVEL PARA END]--------------------------------------------------
  Future<int> setNovelParaList(
    String chapUrl,
    List<String> paraList,
    String headerTitle,
  ) async {
    try {
      String paraListStr = jsonEncode(paraList);
      return into(novelParaList).insertOnConflictUpdate(
        NovelParaListCompanion(
          chapUrl: Value(chapUrl),
          content: Value(paraListStr),
          headerTitle: Value(headerTitle),
        ),
      );
    } catch (e) {
      logger?.error("DB ERROR", e);
      return -1;
    }
  }

  Future<(String?, List<String>?)> getNovelParaList(String chapUrl) async {
    try {
      final paraListObj = await (select(
        novelParaList,
      )..where((tbl) => tbl.chapUrl.equals(chapUrl))).getSingleOrNull();
      if (paraListObj == null) {
        return (null, null);
      }
      var paraList = jsonDecode(paraListObj.content);
      if (paraList is List && paraList.every((e) => e is String)) {
        List<String> urlListStr = List<String>.from(paraList);
        return (paraListObj.headerTitle, urlListStr);
      } else {
        return (null, null);
      }
    } catch (e) {
      logger?.error("DB ERROR", e);
      return (null, null);
    }
  }

  Future<void> deleteNovelParaList(String chapUrl) async {
    await (delete(
      novelParaList,
    )..where((tbl) => tbl.chapUrl.equals(chapUrl))).go();
  }
  // --------------------------------[GET NOVEL PARA END]--------------------------------------------------

  // Future<int> insertChapterList(List<ChapterObj> list) {
  //   if (list.isEmpty) {
  //     throw Exception("Chap list len is 0");
  //   }

  //   return into(chapList).insertOnConflictUpdate(
  //     ChapListCompanion(
  //       chapList: Value(list),
  //       NCUrl: Value(list.first.NCUrl), // You must set this field too
  //     ),
  //   );
  // }

  // Future<List<ChapterObj>> getFirstChapterList() async {
  //   final row = await select(chapList).getSingleOrNull();
  //   return row?.chapList ?? [];
  // }

  Future<void> clearCache() async {
    try {
      final baseDir = await getApplicationDocumentsDirectory();
      final imgDirPath = '${baseDir.path}/imgFolder';
      final imgDir = Directory(imgDirPath);

      //-----------------------DELETING img and imgObj if not downloaded [START] ----------------------------------------

      final notDownloadedChapUrls = select(chapTable)
        ..where((chap) => chap.isDownloaded.equals(false))
        ..map((chap) => chap.chapUrl);

      // Get matching ImgList entries
      final imgListEntries = await (select(
        imgList,
      )..where((img) => img.chapUrl.isInQuery(notDownloadedChapUrls))).get();

      // Collect file deletion tasks
      final deletionTasks = <Future<void>>[];

      for (var imgObj in imgListEntries) {
        final decoded = jsonDecode(imgObj.content);

        if (decoded is List && decoded.every((e) => e is String)) {
          final urlListStr = decoded.cast<String>();

          for (var imgUrl in urlListStr) {
            final filename = getFilteredFileName(imgUrl);
            final filePath = '${imgDir.path}/$filename';
            final file = File(filePath);

            // Delete without checking exists()
            deletionTasks.add(file.delete().catchError((_) {}));
          }
        }
      }

      // Wait for all deletions in parallel
      await Future.wait(deletionTasks);

      // Delete matching ImgList rows in DB
      await (delete(
        imgList,
      )..where((img) => img.chapUrl.isInQuery(notDownloadedChapUrls))).go();

      //-----------------------DELETING img and imgObj if not downloaded [END] ----------------------------------------

      // final list =
      //     await (select(imgList)..where(
      //           (img) => img.chapUrl.isInQuery(
      //             select(chapTable)
      //               ..where((chap) => chap.isDownloaded.equals(false))
      //               ..map((chap) => chap.chapUrl),
      //           ),
      //         ))
      //         .get();

      // for (var imgObj in list) {
      //   var urlList = jsonDecode(imgObj.content);
      //   if (urlList is List && urlList.every((e) => e is String)) {
      //     List<String> urlListStr = List<String>.from(urlList);
      //     for (var imgUrl in urlListStr) {
      //       final filename = getFilteredFileName(imgUrl);
      //       final filePath = '${imgDir.path}/$filename';
      //       final file = File(filePath);
      //       if ((await file.exists())) {
      //         await file.delete();
      //       }
      //     }
      //   }
      // }
      // await (delete(imgList)..where(
      //       (img) => img.chapUrl.isInQuery(
      //         select(chapTable)
      //           ..where((chap) => chap.isDownloaded.equals(false))
      //           ..map((chap) => chap.chapUrl),
      //       ),
      //     ))
      //     .go();

      // final list = (await select(imgList)
      //   ..where(
      //     (e) => e.chapUrl.isInQuery(
      //       select(chapTable)
      //         ..where((chap) => chap.isDownloaded.equals(false))
      //         ..map((chap) => chap.chapUrl),
      //     ),
      //   ));
      // final list = (await select(imgList).get());
      // for (var imgObj in list) {
      //   var urlList = jsonDecode(imgObj.content);
      //   if (urlList is List && urlList.every((e) => e is String)) {
      //     List<String> urlListStr = List<String>.from(urlList);
      //     for (var imgUrl in urlListStr) {
      //       final filename = getFilteredFileName(imgUrl);
      //       final filePath = '${imgDir.path}/$filename';
      //       final file = File(filePath);
      //       if ((await file.exists())) {
      //         await file.delete();
      //       }
      //     }
      //   }
      // }

      await (delete(nCTable)..where((tbl) => tbl.isFav.equals(false))).go();

      await transaction(() async {
        await customStatement('''
          DELETE FROM chap_table
          WHERE n_c_id NOT IN (SELECT n_c_id FROM n_c_table)
        ''');
        await customStatement('''
          DELETE FROM update_n_c_table
          WHERE n_c_id NOT IN (SELECT n_c_id FROM n_c_table)
        ''');
        // await customStatement('''
        //   DELETE FROM img_list
        //   WHERE chap_url IN (
        //     SELECT chap_url FROM chap_table
        //     WHERE is_downloaded = 0
        //   )
        // ''');
        // await delete(imgList).go();
        await customStatement('''
          DELETE FROM novel_para_list
          WHERE chap_url IN (
            SELECT chap_url FROM chap_table
            WHERE is_downloaded = 0
          )
        ''');
      });
    } catch (e) {
      print(e);
    }

    // Compact the database to reclaim disk space
    try {
      await compactDatabase();
    } catch (e) {
      print('compactDatabase error: $e');
    }
  }

  Future<void> clearDb() async {
    await transaction(() async {
      await delete(chapTable).go();
      await delete(nCTable).go();
      await delete(updateNCTable).go();
      await delete(imgList).go();
      await delete(novelParaList).go();
    });
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      // This deletes all old data — good for dev only
      // await migrator.deleteTable(nctablename); // optional
      await migrator.createAll();
    },
  );

  /// Compacts the database by checkpointing the WAL and running VACUUM.
  /// This reclaims disk space after deletions.
  Future<void> compactDatabase() async {
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await customStatement('VACUUM');
  }

  /// Scans imgFolder and deletes files not referenced by any DB entry.
  /// This handles orphaned files from interrupted downloads or URL changes.
  Future<int> cleanOrphanedFiles() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final imgDir = Directory('${baseDir.path}/imgFolder');
    if (!await imgDir.exists()) return 0;

    // Collect all filenames referenced in DB
    final allImgEntries = await select(imgList).get();
    final referencedFiles = <String>{};
    for (var entry in allImgEntries) {
      try {
        final decoded = jsonDecode(entry.content);
        if (decoded is List) {
          for (var url in decoded) {
            referencedFiles.add(getFilteredFileName(url.toString()));
          }
        }
      } catch (_) {}
    }

    // Delete files not in the referenced set
    int deletedCount = 0;
    await for (var entity in imgDir.list()) {
      if (entity is File) {
        final name = entity.path.split('/').last;
        if (!referencedFiles.contains(name)) {
          try {
            await entity.delete();
            deletedCount++;
          } catch (_) {}
        }
      }
    }
    return deletedCount;
  }

  static QueryExecutor _openConnection() {
    PersistentLogger.create(debugMode: true).then((l) {
      logger = l;
    });
    return driftDatabase(
      name: 'my_database',
      native: const DriftNativeOptions(
        // By default, `driftDatabase` from `package:drift_flutter` stores the
        // database files in `getApplicationDocumentsDirectory()`.
        databaseDirectory: getApplicationSupportDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  }
}
