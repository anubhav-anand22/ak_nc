import 'package:ak_nc/db/mainDb.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/db/db.dart';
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

class CN_Class implements Scrapper {
  static const String _id = "READ_NOVEL_FULL";
  static const String _baseUrl = "https://readnovelfull.com";
  static const String _displayName = "Read novel Full";
  static const String _thumbnail = "$_baseUrl/img/favicon.ico";
  static MainNCTypes get _type => MainNCTypes.NOVEL;

  static final CN_Class _instance = CN_Class._internal();

  factory CN_Class() => _instance;

  CN_Class._internal();

  @override
  String get baseUrl => _baseUrl;

  @override
  String get thumbnail => _thumbnail;

  @override
  MainNCTypes get type => _type;

  @override
  String get scrapperDisplayName => _displayName;

  @override
  String get scrapperId => _id;

  @override
  Future<List<String>?> getImageUrls(String url) {
    // TODO: implement getImageUrls
    throw UnimplementedError();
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
  Future<List<Scrapper_basic_obj>> getLatest() {
    // TODO: implement getLatest
    throw UnimplementedError();
  }

  @override
  Future<List<Scrapper_basic_obj>> search(String query) async {
    final uri = Uri.parse(
      "$_baseUrl/novel-list/search",
    ).replace(queryParameters: {'keyword': query});
    var res = await http
        .get(
          uri,
          headers: {
            "User-Agent":
                'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
          },
        )
        .timeout(const Duration(seconds: 6));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Novel read full http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> items = document.querySelectorAll(
      ".col-novel-main .list .row",
    );

    List<Scrapper_basic_obj> scrappedItems = [];

    for (var item in items) {
      Element? imgEl = item.querySelector("img");
      Element? aEl = item.querySelector("a");
      scrappedItems.add(
        Scrapper_basic_obj(
          name: imgEl?.attributes["alt"] ?? '',
          thumbnail: imgEl?.attributes["src"] ?? '',
          link: "$_baseUrl${aEl!.attributes["href"] ?? ''}",
          scrapperNCType: _type,
          scrapperId: _id,
        ),
      );
    }

    return scrappedItems;
  }

  @override
  Future<(String?, List<String>?)> getNovelParas(
    String url,
    CancelToken? cancelToken,
  ) async {
    var (String? dbHeaderTitle, List<String>? dbParaList) =
        await DatabaseProvider.appDatabase.getNovelParaList(url);

    // print(dbParaList != null && dbParaList.isNotEmpty);
    // print(dbParaList);

    if (dbParaList != null && dbHeaderTitle != null && dbParaList.isNotEmpty) {
      // (String?, List<String>?) [a,b] = dbParaListData;
      print(
        "--------------------------------------------------------------------------------- chche hit (novel para list) -------------------",
      );
      return (dbHeaderTitle, dbParaList);
    }

    final uri = Uri.parse(url);
    var res = await http
        .get(
          uri,
          headers: {
            "User-Agent":
                'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
          },
        )
        .timeout(const Duration(seconds: 6));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Novel read full http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> paras = document.querySelectorAll("#chr-content p");

    List<String> paraList = [];

    String headerTitle =
        document.querySelector("#chr-content h3")?.text.trim() ?? "";

    for (var para in paras) {
      String txt = para.text.trim();
      if (txt.isNotEmpty) {
        paraList.add(txt);
      }
    }

    await DatabaseProvider.appDatabase.setNovelParaList(
      url,
      paraList,
      headerTitle,
    );

    return (headerTitle, paraList);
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
      .get(
        uri,
        headers: {
          "User-Agent":
              'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
        },
      )
      .timeout(const Duration(seconds: 6));

  print(res.statusCode);

  if (res.statusCode >= 300) {
    throw Exception("Manga park http error code : ${res.statusCode}");
  }

  Document document = html_parser.parse(res.body);

  Element? imgEl = document.querySelector(".book img");
  Element? descEl = document.querySelector(".desc-text");
  List<Element> infoList = document.querySelectorAll(".info li");
  String statusElTxt = "";
  String author = "";
  String tags = "";
  for (var info in infoList) {
    if (info.querySelector("h3")?.text.trim().toLowerCase() == "status:") {
      statusElTxt = info.text.trim().toLowerCase().replaceAll("status:", "");
    } else if (info.querySelector("h3")?.text.trim().toLowerCase() ==
        "author:") {
      author = info.text.trim().toLowerCase().replaceAll("author:", "");
    } else if (info.querySelector("h3")?.text.trim().toLowerCase() ==
        "genre:") {
      tags = info.text.trim().toLowerCase().replaceAll("genre:", "");
    }
  }

  // String statusElTxt =
  //     document.querySelector("main span.font-bold.uppercase")?.text ?? "";
  // String author =
  //     document.querySelector('div[q\\:key="tz_4"] > a.link')?.text ?? "";
  // String tags = document
  //     .querySelectorAll('main div[q\\:key="30_2"] > span')
  //     .map((el) => el.text)
  //     .join(" ");
  NCStatus status = statusElTxt == "completed"
      ? NCStatus.completed
      : statusElTxt == "ongoing"
      ? NCStatus.onGoing
      : (statusElTxt == "HIATUS" || statusElTxt == "PENDING")
      ? NCStatus.paused
      : NCStatus.canceled;

  String novelId =
      document.querySelector("#rating")?.attributes["data-novel-id"] ?? "";

  final chapUri = Uri.parse(
    "https://readnovelfull.com/ajax/chapter-archive?novelId=$novelId",
  );
  var chapRes = await http
      .get(
        chapUri,
        headers: {
          "User-Agent":
              'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
        },
      )
      .timeout(const Duration(seconds: 6));

  if (chapRes.statusCode >= 300) {
    throw Exception("Manga park http error code : ${chapRes.statusCode}");
  }

  Document chapDocument = html_parser.parse(chapRes.body);

  List<Element> chapElList = chapDocument.querySelectorAll("ul li a");

  NCObj ncObj = NCObj(
    NCId: url,
    NCInfoPageLink: url,
    thumbnail: imgEl?.attributes["src"] ?? '',
    title: imgEl?.attributes["alt"] ?? '',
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

  int chapSortNumMut = chapElList.length;

  List<ChapterObj> chapObjList = [];
  List<ChapterObj> latestChapObjList = [];

  for (var chapElEnt in chapElList.asMap().entries) {
    // Element? aEl = chapEl.querySelector("a");
    final chapElKey = chapElEnt.key;
    final chapEl = chapElEnt.value;

    String chapUrl = '$baseUrl${chapEl.attributes['href']}';
    String chapName = chapEl.attributes['title'] ?? "";
    List<String> chapUrlParts = chapUrl.split("/");
    String chapId =
        chapUrlParts[chapUrlParts.length - 2] +
        chapUrlParts[chapUrlParts.length - 1];
    // String? providerName = chapEl
    //     .querySelector('div[q\\:key="0L_1"] a span')
    //     ?.text;
    // String? releaseDateTxt = chapEl
    //     .querySelector('time[q\\:key="ST_1"]')
    //     ?.attributes["data-time"];
    int chapSortNum = chapElList.length - chapElKey;
    chapSortNumMut--;
    // DateTime? releaseDate;

    // if (releaseDateTxt != null) {
    //   int epochMillis = int.parse(releaseDateTxt);

    //   releaseDate = DateTime.fromMillisecondsSinceEpoch(epochMillis);
    // }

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
        providerName: null,
        releaseDate: null,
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
    //   providerName: null,
    //   releaseDate: null,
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
