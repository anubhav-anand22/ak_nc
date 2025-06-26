import 'package:ak_nc/db/db.dart';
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
    var res = await http.get(uri);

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
      print(imgEl!.attributes); // Output: Hello\nWorld
      print("$_baseUrl${aEl!.attributes["href"] ?? ''}");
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
  Future<ScrapperInfoReturnObj> getInfoPageData(
    String url,
    bool isLatest,
  ) async {
    final db = DatabaseProvider.appDatabase;

    NCObj? ncDbObj = await db.getNC(url);

    Future<ScrapperInfoReturnObj> getLatest() async {
      final uri = Uri.parse(url);
      var res = await http.get(uri);

      print(res.statusCode);

      if (res.statusCode >= 300) {
        throw Exception("Manga park http error code : ${res.statusCode}");
      }

      Document document = html_parser.parse(res.body);

      Element? imgEl = document.querySelector("img");
      Element? descEl = document.querySelector(".prose");

      List<Element> chapElList = document.querySelectorAll(
        "main div div div div.group div.px-2",
      );

      int chapSortNumMut = chapElList.length;

      List<ChapterObj> chapObjList = [];

      for (var chapEl in chapElList) {
        Element? aEl = chapEl.querySelector("a");

        String chapUrl = '$_baseUrl${aEl?.attributes['href']}';
        String chapName = aEl?.text ?? "";
        String chapId = chapUrl.split("/").last;
        int chapSortNum = chapSortNumMut;
        chapSortNumMut--;

        chapObjList.add(
          ChapterObj(
            chapUrl: chapUrl,
            chapName: chapName,
            chapId: chapId,
            chapSortNum: chapSortNum,
            NCId: url,
            isDownloaded: false,
            progress: 0,
            scrapperId: _id,
            scrapperNCType: _type,
          ),
        );
      }

      db.insertChapterList(chapObjList);

      DateTime now = DateTime.now();

      NCObj ncObj = NCObj(
        NCId: url,
        NCInfoPageLink: url,
        thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
        title: imgEl?.attributes["alt"] ?? '',
        description: descEl?.text ?? "",
        scrapperId: _id,
        scrapperNCType: _type,
        lastReadChapId: ncDbObj?.lastReadChapId,
        createdAt: ncDbObj?.createdAt ?? now,
        updatedAt: ncDbObj?.updatedAt ?? now,
        lastReadAt: ncDbObj?.lastReadAt ?? now,
        isFav: ncDbObj?.isFav ?? false,
      );

      db.insertNC(ncObj);

      return ScrapperInfoReturnObj(chapObjList: chapObjList, ncObj: ncObj);
    }

    if (isLatest || ncDbObj == null) {
      return await getLatest();
    } else {
      List<ChapterObj> chapObjList = await db.getChapterList(ncDbObj.NCId);
      return ScrapperInfoReturnObj(ncObj: ncDbObj, chapObjList: chapObjList);
    }

    // final uri = Uri.parse(url);
    // var res = await http.get(uri);

    // print(res.statusCode);

    // if (res.statusCode >= 300) {
    //   throw Exception("Manga park http error code : ${res.statusCode}");
    // }

    // final db = DatabaseProvider.appDatabase;

    // Document document = html_parser.parse(res.body);

    // Element? imgEl = document.querySelector("img");
    // Element? descEl = document.querySelector(".prose");

    // List<Element> chapElList = document.querySelectorAll(
    //   "main div div div div.group div.px-2",
    // );

    // int chapSortNumMut = chapElList.length;

    // List<ChapterObj> chapObjList = [];

    // for (var chapEl in chapElList) {
    //   Element? aEl = chapEl.querySelector("a");

    //   String chapUrl = '$_baseUrl${aEl?.attributes['href']}';
    //   String chapName = aEl?.text ?? "";
    //   String chapId = chapUrl.split("/").last;
    //   int chapSortNum = chapSortNumMut;
    //   chapSortNumMut--;

    //   chapObjList.add(
    //     ChapterObj(
    //       chapUrl: chapUrl,
    //       chapName: chapName,
    //       chapId: chapId,
    //       chapSortNum: chapSortNum,
    //       NCId: url,
    //       isDownloaded: false,
    //       progress: 0,
    //       scrapperId: _id,
    //       scrapperNCType: _type,
    //     ),
    //   );
    // }

    // db.insertChapterList(chapObjList);

    // DateTime now = DateTime.now();

    // NCObj ncObj = NCObj(
    //   NCId: url,
    //   NCInfoPageLink: url,
    //   thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
    //   title: imgEl?.attributes["alt"] ?? '',
    //   description: descEl?.text ?? "",
    //   scrapperId: _id,
    //   scrapperNCType: _type,
    //   lastReadChapId: null,
    //   createdAt: now,
    //   updatedAt: now,
    //   lastReadAt: now,
    //   isFav: false,
    // );

    // db.insertNC(ncObj);
  }
}
