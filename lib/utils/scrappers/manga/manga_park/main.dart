import 'dart:convert';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/db/mainDb.dart';
import 'package:ak_nc/utils/enum/NCStatus.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import '../../../models/scrapper_basic_obj.dart';
import '../../../enum/MainNCTypes.dart';
import '../../../abstract_class/Scrapper.dart';

class CN_Class implements Scrapper {
  static const String _id = "MANGA_PARK";
  static const String _baseUrl = "https://mangapark.io";
  static const String _displayName = "Manga Park";
  static const String _thumbnail = "$_baseUrl/static-assets/img/favicon.ico";
  static MainNCTypes get _type => MainNCTypes.COMIC;

  static final CN_Class _instance = CN_Class._internal();

  factory CN_Class() => _instance;

  CN_Class._internal();

  @override
  String get thumbnail => _thumbnail;

  @override
  String get baseUrl => _baseUrl;

  @override
  String get scrapperId => _id;

  @override
  String get scrapperDisplayName => _displayName;

  @override
  MainNCTypes get type => _type;

  @override
  Future<List<Scrapper_basic_obj>> getLatest() async {
    var res = await http
        .get(Uri.parse("https://mangapark.io/latest/2"))
        .timeout(const Duration(seconds: 6));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> items = document.querySelectorAll(
      "main div div div.pt-3 div.pb-3",
    );

    List<Scrapper_basic_obj> scrappedItems = [];

    for (var item in items) {
      Element? imgEl = item.querySelector("img");
      Element? aEl = item.querySelector("a");
      print(imgEl!.attributes); // Output: Hello\nWorld
      scrappedItems.add(
        Scrapper_basic_obj(
          name: imgEl.attributes["alt"] ?? '',
          thumbnail: "$_baseUrl${imgEl.attributes["src"] ?? ''}",
          link: "$_baseUrl${aEl!.attributes["href"] ?? ''}",
          scrapperNCType: _type,
          scrapperId: _id,
        ),
      );
    }

    return scrappedItems;
  }

  @override
  Future<List<Scrapper_basic_obj>> search(String query) async {
    final uri = Uri.parse(
      "https://mangapark.io/search",
    ).replace(queryParameters: {'word': query});
    var res = await http
        .get(uri, headers: {'Cookie': 'nsfw=2;'})
        .timeout(const Duration(seconds: 6));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> items = document.querySelectorAll("main div.grid div.pb-5");

    List<Scrapper_basic_obj> scrappedItems = [];

    for (var item in items) {
      Element? imgEl = item.querySelector("img");
      Element? aEl = item.querySelector("a");
      scrappedItems.add(
        Scrapper_basic_obj(
          name: imgEl?.attributes["alt"] ?? '',
          thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
          link: "$_baseUrl${aEl!.attributes["href"] ?? ''}",
          scrapperNCType: _type,
          scrapperId: _id,
        ),
      );
    }

    return scrappedItems;
  }

  @override
  Future<ScrapperInfoReturnObj> getInfoPageData(
    String url,
    bool isLatest,
  ) async {
    final db = DatabaseProvider.appDatabase;
    DateTime now = DateTime.now();
    print(
      '--------------------------------- getting date 1 isLatest: $isLatest',
    );

    NCObj? ncDbObj;

    try {
      ncDbObj = await db.getNC(url);
    } catch (e) {
      print(e);
    }

    if (isLatest) {
      print(
        '--------------------------------- getting date 3 isLatest: $isLatest',
      );
      return await getLatestInfoPageDataHelperFn(
        isLatest,
        url,
        _baseUrl,
        _id,
        _type,
        now,
        ncDbObj,
        db,
      );
    } else if (ncDbObj == null) {
      print(
        '--------------------------------- getting date 4 isLatest: $isLatest',
      );
      return await getLatestInfoPageDataHelperFn(
        isLatest,
        url,
        _baseUrl,
        _id,
        _type,
        now,
        ncDbObj,
        db,
      );
    } else {
      print(
        '--------------------------------- getting date isLatest from db: $isLatest',
      );
      List<ChapterObj> chapObjList = await db.getChapterList(ncDbObj.NCId);
      return ScrapperInfoReturnObj(
        ncObj: ncDbObj,
        chapObjList: chapObjList,
        latestChaps: [],
      );
    }
  }

  @override
  Future<List<String>?> getImageUrls(String chapUrl) async {
    try {
      List<String>? dbImgList = await DatabaseProvider.appDatabase.getImgList(
        chapUrl,
      );

      print(dbImgList != null && dbImgList.isNotEmpty);
      print(dbImgList);

      if (dbImgList != null && dbImgList.isNotEmpty) {
        print(
          "--------------------------------------------------------------------------------- chche hit (img list) -------------------",
        );
        return dbImgList;
      }

      var res = await http
          .get(Uri.parse(chapUrl))
          .timeout(const Duration(seconds: 6));

      print(res.statusCode);

      if (res.statusCode >= 300) {
        throw Exception("Manga park http error code : ${res.statusCode}");
      }

      Document document = html_parser.parse(res.body);

      List<Element> scriptElList = document.querySelectorAll("script");

      List<String> imgList = [];

      for (var scriptEl in scriptElList) {
        if (scriptEl.attributes["type"] != "qwik/json") continue;
        String jsonRaw = scriptEl.text.trim();
        Map<String, dynamic> data = jsonDecode(jsonRaw);

        var objsList = data["objs"];

        if (objsList is List) {
          for (var item in objsList) {
            if (item is String &&
                item.startsWith("https://s") &&
                item.contains("/media/") &&
                !item.contains("/amim/")) {
              print(item);
              imgList.add(item);
            }
          }
        }
      }

      await DatabaseProvider.appDatabase.setImgList(chapUrl, imgList);

      return imgList;
    } catch (e) {
      print(e);
      return null;
    }
  }

  @override
  Future<(String?, List<String>?)> getNovelParas(
    String url,
    CancelToken? cancelToken,
  ) {
    // TODO: implement getNovelParas
    throw UnimplementedError();
  }
}

Future<ScrapperInfoReturnObj> getLatestInfoPageDataHelperFn(
  bool isLatest,
  String url,
  String baseUrl,
  String id,
  MainNCTypes type,
  DateTime now,
  NCObj? ncDbObj,
  AppDatabase db,
) async {
  print('--------------------------------- getting date 2 isLatest: $isLatest');
  final uri = Uri.parse(url);
  var res = await http
      .get(uri, headers: {'Cookie': 'nsfw=2;'})
      .timeout(const Duration(seconds: 6));

  print(res.statusCode);

  if (res.statusCode >= 300) {
    throw Exception("Manga park http error code : ${res.statusCode}");
  }

  Document document = html_parser.parse(res.body);

  Element? imgEl = document.querySelector("main div.flex img");
  Element? descEl = document.querySelector(".prose");
  String statusElTxt =
      document.querySelector("main span.font-bold.uppercase")?.text ?? "";
  String author =
      document.querySelector('div[q\\:key="tz_4"] > a.link')?.text ?? "";
  String tags = document
      .querySelectorAll('main div[q\\:key="30_2"] > span')
      .map((el) => el.text)
      .join(" ");
  NCStatus status = statusElTxt == "COMPLETED"
      ? NCStatus.completed
      : statusElTxt == "ONGOING"
      ? NCStatus.onGoing
      : (statusElTxt == "HIATUS" || statusElTxt == "PENDING")
      ? NCStatus.paused
      : NCStatus.canceled;

  List<Element> chapElList = document.querySelectorAll(
    "main div div div div.group div.px-2",
  );

  final oldDbNcObj = await db.getNC(url);

  String title = (imgEl?.attributes["alt"] ?? '').trim();
  String thumbnail = ("$baseUrl${imgEl?.attributes["src"] ?? ''}").trim();

  NCObj ncObj = NCObj(
    NCId: url,
    NCInfoPageLink: url,
    thumbnail: (thumbnail.isEmpty ? oldDbNcObj?.thumbnail : thumbnail) ?? "",
    title: (title.isEmpty ? oldDbNcObj?.title : title) ?? "",
    description: descEl?.text ?? "",
    scrapperId: id,
    author: author,
    tags: tags,
    scrapperNCType: type,
    status: status,
    lastReadChapId: ncDbObj?.lastReadChapId,
    createdAt: ncDbObj?.createdAt ?? now,
    updatedAt: ncDbObj?.updatedAt ?? now,
    lastReadAt: ncDbObj?.lastReadAt ?? now,
    isFav: ncDbObj?.isFav ?? false,
  );

  await db.insertNC(ncObj);

  int chapSortNumMut = 0;
  // int chapSortNumMut = chapElList.length;

  List<ChapterObj> chapObjList = [];
  List<ChapterObj> latestChapObjList = [];

  for (var chapEl in chapElList) {
    Element? aEl = chapEl.querySelector("a");

    String chapUrl = '$baseUrl${aEl?.attributes['href']}';
    String chapName = aEl?.text ?? "";
    // String chapId = chapUrl.split("/").last;
    List<String> chapUrlParts = chapUrl.split("/");
    String chapId =
        chapUrlParts[chapUrlParts.length - 2] +
        chapUrlParts[chapUrlParts.length - 1];
    String? providerName = chapEl
        .querySelector('div[q\\:key="0L_1"] a span')
        ?.text;
    String? releaseDateTxt = chapEl
        .querySelector('time[q\\:key="ST_1"]')
        ?.attributes["data-time"];
    int chapSortNum = chapSortNumMut;
    chapSortNumMut++;
    // chapSortNumMut--;
    DateTime? releaseDate;

    if (releaseDateTxt != null) {
      int epochMillis = int.parse(releaseDateTxt);

      releaseDate = DateTime.fromMillisecondsSinceEpoch(epochMillis);
    }

    final chapObjFromDb = await db.getChapter(chapId);

    if (chapObjFromDb == null) {
      final chapObj = ChapterObj(
        chapUrl: chapUrl,
        chapName: chapName,
        chapId: chapId,
        chapSortNum: chapSortNum,
        NCId: url,
        isDownloaded: false,
        progress: 0,
        scrapperId: id,
        scrapperNCType: type,
        providerName: providerName,
        releaseDate: releaseDate,
      );

      latestChapObjList.add(chapObj);
      chapObjList.add(chapObj);
    } else {
      chapObjList.add(chapObjFromDb);
    }

    // var chapObj = ChapterObj(
    //   chapUrl: chapUrl,
    //   chapName: chapName,
    //   chapId: chapId,
    //   chapSortNum: chapSortNum,
    //   NCId: url,
    //   isDownloaded: false,
    //   progress: 0,
    //   scrapperId: id,
    //   scrapperNCType: type,
    //   providerName: providerName,
    //   releaseDate: releaseDate,
    // );

    // if (!(await db.doesCapExists(chapId))) {
    //   latestChapObjList.add(chapObj);
    // }

    // chapObjList.add(chapObj);
  }

  await db.insertChapterList(chapObjList);

  return ScrapperInfoReturnObj(
    chapObjList: chapObjList,
    ncObj: ncObj,
    latestChaps: latestChapObjList,
  );
}
