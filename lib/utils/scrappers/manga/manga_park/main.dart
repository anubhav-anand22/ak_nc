import 'dart:convert';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/enum/NCStatus.dart';
import 'package:ak_nc/utils/helperFn/getLatestInfoPageDataHelperFn.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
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
  static MainNCTypes get _type => MainNCTypes.COMIC;

  static final CN_Class _instance = CN_Class._internal();

  factory CN_Class() => _instance;

  CN_Class._internal();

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
    var res = await http.get(Uri.parse("https://mangapark.io/latest/2"));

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
    var res = await http.get(uri, headers: {'Cookie': 'nsfw=2;'});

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
      return ScrapperInfoReturnObj(ncObj: ncDbObj, chapObjList: chapObjList);
    }
  }

  @override
  Future<List<String>?> getImageUrls(String chapUrl) async {
    try {
      List<String>? dbImgList = await DatabaseProvider.tmpDatabase.getImgList(
        chapUrl,
      );

      print(dbImgList != null && dbImgList.isNotEmpty);
      print(dbImgList);

      if (dbImgList != null && dbImgList.isNotEmpty) {
        print("--------------------------------------------------------------------------------- chche hit (img list) -------------------");
        return dbImgList;
      }

      var res = await http.get(Uri.parse(chapUrl));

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

      await DatabaseProvider.tmpDatabase.setImgList(chapUrl, imgList);

      return imgList;
    } catch (e) {
      print(e);
      return null;
    }
  }
}
