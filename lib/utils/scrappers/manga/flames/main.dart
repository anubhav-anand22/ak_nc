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
  static const String _id = "FLAMES";
  static const String _baseUrl = "https://flamecomics.xyz";
  static const String _displayName = "Flames";
  static const String _thumbnail = "$_baseUrl/favicon.ico";
  static MainNCTypes get _type => MainNCTypes.COMIC;

  // https://flamecomics.xyz/_next/data/yOnAxDgYKyfv1Pc4l6PDW/genre/horror.json?genre=horror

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
    final uri = Uri.parse("https://comick.art/api/search").replace(
      queryParameters: {
        'q': query,
        "order_by": "created_at",
        "order_direction": "desc",
        "showAll": "false",
        "exclude_mylist": "false",
        "page": "1",
        "type": "tachiyomi",
        // "type": "comic",
      },
    );
    print("uuuuuuuuuuuuuuuuuuuuuu $uri");
    var res = await http.get(uri).timeout(const Duration(seconds: 6));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    List<Scrapper_basic_obj> scrappedItems = [];

    final searchJson = jsonDecode(res.body);
    final dataArr = searchJson["data"];

    for (Map<String, dynamic> data in dataArr) {
      String thumbnail = data["default_thumbnail"];
      //  ?? "https://meo.comick.pictures/${data["md_covers"][0]["b2key"]}";

      // String thumbnail =
      //     "https://cdn1.comicknew.pictures/${data["slug"] ?? ''}/covers/ec809bee.webp";
      print(thumbnail);
      String name = data["title"] ?? data["titles"][0];
      scrappedItems.add(
        Scrapper_basic_obj(
          name: name,
          thumbnail: thumbnail,
          link: "$_baseUrl/comic/${data["slug"] ?? ''}",
          scrapperNCType: _type,
          scrapperId: _id,
        ),
      );
    }

    // Document document = html_parser.parse(res.body);

    // List<Element> items = document.querySelectorAll("main div.grid div.pb-5");

    // for (var item in items) {
    //   Element? imgEl = item.querySelector("img");
    //   Element? aEl = item.querySelector("a");
    //   scrappedItems.add(
    //     Scrapper_basic_obj(
    //       name: imgEl?.attributes["alt"] ?? '',
    //       thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
    //       link: "$_baseUrl${aEl!.attributes["href"] ?? ''}",
    //       scrapperNCType: _type,
    //       scrapperId: _id,
    //     ),
    //   );
    // }

    return scrappedItems;
  }

  @override
  Future<ScrapperInfoReturnObj> getInfoPageData(
    String url,
    bool isLatest,
  ) async {
    try {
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
    } catch (e) {
      print(e);
      throw Exception(e);
    }
  }

  @override
  Future<List<String>?> getImageUrls(String imgApiUrl) async {
    try {
      List<String>? dbImgList = await DatabaseProvider.appDatabase.getImgList(
        imgApiUrl,
      );

      print(dbImgList != null && dbImgList.isNotEmpty);
      print(dbImgList);

      if (dbImgList != null && dbImgList.isNotEmpty) {
        print(
          "--------------------------------------------------------------------------------- chche hit (img list) -------------------",
        );
        return dbImgList;
      } else {
        print(
          "--------------------------------------------------------------------------------- chche miss (img list) -------------------",
        );
      }

      print(imgApiUrl);

      final uri = Uri.parse(
        imgApiUrl,
        // "https://comick.art/api/chapter/$hid?tachiyomi=true",
      );

      print(uri);

      var res = await http.get(uri).timeout(const Duration(seconds: 20));

      print(res.statusCode);

      if (res.statusCode >= 300) {
        throw Exception("Manga park http error code : ${res.statusCode}");
      }

      List<String> imgList = [];

      final data = jsonDecode(res.body);

      List<dynamic> jsonImgList = data["chapter"]["images"];

      imgList = jsonImgList.map((e) {
        final url = e?["url"];
        print("-------------url-------- $url");
        if (url is String) {
          return url;
        }
        return "";
      }).toList();

      // Document document = html_parser.parse(res.body);

      // List<Element> scriptElList = document.querySelectorAll("script");

      // for (var scriptEl in scriptElList) {
      //   if (scriptEl.attributes["type"] != "qwik/json") continue;
      //   String jsonRaw = scriptEl.text.trim();
      //   Map<String, dynamic> data = jsonDecode(jsonRaw);

      //   var objsList = data["objs"];

      //   if (objsList is List) {
      //     for (var item in objsList) {
      //       if (item is String &&
      //           item.startsWith("https://s") &&
      //           item.contains("/media/") &&
      //           !item.contains("/amim/")) {
      //         print(item);
      //         imgList.add(item);
      //       }
      //     }
      //   }
      // }

      await DatabaseProvider.appDatabase.setImgList(imgApiUrl, imgList);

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
  String slug = url.split("?").first.split("/").last;
  final infoUri = Uri.parse("https://comick.art/comic/$slug");
  // final infoUri = Uri.parse("https://api.comick.fun/comic/apZ8Lura/chapters?lang=all&tachiyomi=true&page=1");
  var res = await http.get(infoUri).timeout(const Duration(seconds: 20));

  print(res.statusCode);

  if (res.statusCode >= 300) {
    throw Exception("comick http error code : ${res.statusCode}");
  }

  // final infoPageData = jsonDecode(res.body);
  Document document = html_parser.parse(res.body);

  // String hid = infoPageData["comic"]["hid"];
  final thumbnailImgList = document.querySelectorAll("img.object-top");

  String thumbnail = "";
  String title = "";

  for (var thumbnailImg in thumbnailImgList) {
    if (thumbnailImg.attributes["src"] != null) {
      thumbnail = thumbnailImg.attributes["src"] ?? "";
      title = thumbnailImg.attributes["alt"] ?? "";
    }
  }

  print(thumbnail);

  // String thumbnail =
  //     infoPageData["comic"]["cover_url"] ??
  //     "https://meo.comick.pictures/${infoPageData["comic"]["md_covers"][0]["b2key"]}";

  // print("--------------- $hid");
  print("--------------- $thumbnail");

  // String tags = "";

  List<dynamic> tagList = [];

  // for (var tagEl in document.querySelectorAll("div.col-span-3 > ul > li")) {
  //   tagList.add(tagEl.text.trim().toLowerCase());
  // }

  // for (var tag in tagList) {
  //   tags += "${tag["md_genres"]["name"]},";
  // }

  String tags = tagList.join(",");

  print("--------------- $tags");

  String author = "";

  for (var tr in document.querySelectorAll("table.mt-3 tr")) {
    final firstTd = (tr.querySelector("td")?.text ?? "").trim().toLowerCase();
    final secondTd = (tr.querySelector("td:nth-child(2)")?.text ?? "")
        .trim()
        .toLowerCase();
    if (firstTd == "authors:") {
      author = secondTd;
    }
  }

  // int StatusNum = infoPageData["comic"]["status"];

  // NCStatus status = StatusNum == 2
  //     ? NCStatus.completed
  //     : StatusNum == 1
  //     ? NCStatus.onGoing
  //     : StatusNum == 4
  //     ? NCStatus.paused
  //     : StatusNum == 3
  //     ? NCStatus.canceled
  //     : NCStatus.unknown;

  NCStatus status = NCStatus.unknown;

  print("--------------- $status");

  NCObj ncObj = NCObj(
    NCId: url,
    NCInfoPageLink: url,
    thumbnail: thumbnail,
    title: title,
    description: document.querySelector("div.comic-desc")?.text ?? "",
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

  var chapPage = 1;

  List<ChapterObj> chapObjList = [];
  List<ChapterObj> latestChapObjList = [];
  List<String> chapNumList = [];

  int sortNum = 0;

  while (chapPage > 0) {
    print("--------------- $chapPage");
    final chapUri = Uri.parse(
      "https://comick.art/api/comics/$slug/chapter-list?page=$chapPage",
    );
    var chapRes = await http.get(chapUri).timeout(const Duration(seconds: 20));
    if (chapRes.statusCode >= 300) {
      throw Exception("comick http error code : ${chapRes.statusCode}");
    }
    final chapData = jsonDecode(chapRes.body);
    // print("--------------- ${chapRes.body.substring(0, 10)}");
    List<dynamic> chapList = chapData["data"];
    print("--------------- ${chapList.length}");
    if (chapList.length < 60) {
      chapPage = -1;
    } else {
      chapPage++;
    }

    // print(chapList.length);

    // chapList.sort((a,b) => b?["group_name"]?[0]?.toString().trim().toLowerCase() == "official" ? 1 : -1);

    // print(chapList.length);
    for (var jsonChapObj in chapList) {
      String? chapNum = jsonChapObj?["chap"];

      if (chapNumList.contains(chapNum)) {
        continue;
      } else {
        chapNumList.add(chapNum ?? "");
      }
      String hid = jsonChapObj["hid"];
      print("-----------hid---- $hid");
      String title = "${chapNum ?? ""} ${jsonChapObj?["title"] ?? "NO TITLE"}";
      // print("----------title----- $title");
      String? providerName = jsonChapObj?["group_name"]?[0];
      // print("---------providerName------ $providerName");
      String? releaseDate =
          jsonChapObj?["publish_at"] ?? jsonChapObj?["created_at"];
      // print("----------releaseDate----- $releaseDate");
      // int? chapSortNum = int.tryParse(chapNum ?? "a");

      final chapObjFromDb = await db.getChapter(hid);

      print(chapObjFromDb == null);
      print(chapObjFromDb?.chapId);
      print(chapObjFromDb?.progress);
      print("${chapObjFromDb?.chapName} - ${chapObjFromDb?.providerName}");

      if (chapObjFromDb == null) {
        final chapObj = ChapterObj(
          chapUrl:
              "$baseUrl/api/comics/$slug/$hid-chapter-$chapNum-${jsonChapObj?["lang"]}",
          // "https://comick.art/api/comics/$slug/$hid-chapter-$chapNum-${jsonChapObj?["lang"]}",
          chapName: title,
          chapId: hid,
          chapSortNum: sortNum,
          // chapSortNum: chapSortNum ?? count,
          NCId: url,
          isDownloaded: false,
          progress: 0,
          scrapperId: id,
          scrapperNCType: type,
          providerName: providerName,
          releaseDate: releaseDate == null ? null : DateTime.parse(releaseDate),
        );

        latestChapObjList.add(chapObj);
        chapObjList.add(chapObj);
      } else {
        chapObjList.add(chapObjFromDb);
      }

      // if (!(await db.doesCapExists(hid))) {
      //   latestChapObjList.add(chapObj);
      // }

      // chapObjList.add(chapObj);
      sortNum++;
    }

    db.insertChapterList(latestChapObjList);
  }

  return ScrapperInfoReturnObj(
    chapObjList: chapObjList,
    ncObj: ncObj,
    latestChaps: latestChapObjList,
  );

  //-------------------------------------------------------------------------------------------

  // Document document = html_parser.parse(res.body);

  // // Element? imgEl = document.querySelector("img");
  // // Element? descEl = document.querySelector(".prose");
  // // String statusElTxt =
  // //     document.querySelector("main span.font-bold.uppercase")?.text ?? "";
  // // String author =
  // //     document.querySelector('div[q\\:key="tz_4"] > a.link')?.text ?? "";
  // // String tags = document
  // //     .querySelectorAll('main div[q\\:key="30_2"] > span')
  // //     .map((el) => el.text)
  // //     .join(" ");
  // // NCStatus status = statusElTxt == "COMPLETED"
  // //     ? NCStatus.completed
  // //     : statusElTxt == "ONGOING"
  // //     ? NCStatus.onGoing
  // //     : (statusElTxt == "HIATUS" || statusElTxt == "PENDING")
  // //     ? NCStatus.paused
  // //     : NCStatus.canceled;

  // List<Element> chapElList = document.querySelectorAll(
  //   "main div div div div.group div.px-2",
  // );

  // // NCObj ncObj = NCObj(
  // //   NCId: url,
  // //   NCInfoPageLink: url,
  // //   thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
  // //   title: imgEl?.attributes["alt"] ?? '',
  // //   description: descEl?.text ?? "",
  // //   scrapperId: _id,
  // //   author: author,
  // //   tags: tags,
  // //   scrapperNCType: _type,
  // //   status: status,
  // //   lastReadChapId: ncDbObj?.lastReadChapId,
  // //   createdAt: ncDbObj?.createdAt ?? now,
  // //   updatedAt: ncDbObj?.updatedAt ?? now,
  // //   lastReadAt: ncDbObj?.lastReadAt ?? now,
  // //   isFav: ncDbObj?.isFav ?? false,
  // // );

  // // db.insertNC(ncObj);

  // int chapSortNumMut = chapElList.length;

  // List<ChapterObj> chapObjList = [];
  // List<ChapterObj> latestChapObjList = [];

  // for (var chapEl in chapElList) {
  //   Element? aEl = chapEl.querySelector("a");

  //   String chapUrl = '$_baseUrl${aEl?.attributes['href']}';
  //   String chapName = aEl?.text ?? "";
  //   // String chapId = chapUrl.split("/").last;
  //   List<String> chapUrlParts = chapUrl.split("/");
  //   String chapId =
  //       chapUrlParts[chapUrlParts.length - 2] +
  //       chapUrlParts[chapUrlParts.length - 1];
  //   String? providerName = chapEl
  //       .querySelector('div[q\\:key="0L_1"] a span')
  //       ?.text;
  //   String? releaseDateTxt = chapEl
  //       .querySelector('time[q\\:key="ST_1"]')
  //       ?.attributes["data-time"];
  //   int chapSortNum = chapSortNumMut;
  //   chapSortNumMut--;
  //   DateTime? releaseDate;

  //   if (releaseDateTxt != null) {
  //     int epochMillis = int.parse(releaseDateTxt);

  //     releaseDate = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  //   }

  //   var chapObj = ChapterObj(
  //     chapUrl: chapUrl,
  //     chapName: chapName,
  //     chapId: chapId,
  //     chapSortNum: chapSortNum,
  //     NCId: url,
  //     isDownloaded: false,
  //     progress: 0,
  //     scrapperId: _id,
  //     scrapperNCType: _type,
  //     providerName: providerName,
  //     releaseDate: releaseDate,
  //   );

  //   if (!(await db.doesCapExists(chapId))) {
  //     latestChapObjList.add(chapObj);
  //   }

  //   chapObjList.add(chapObj);
  // }

  // db.insertChapterList(chapObjList);

  // return ScrapperInfoReturnObj(
  //   chapObjList: chapObjList,
  //   ncObj: ncObj,
  //   latestChaps: latestChapObjList,
  // );
}

// void getChapters(String url, List<String> chapNumList) async {
//   final chapUri = Uri.parse(url);
//   var chapRes = await http.get(chapUri).timeout(const Duration(seconds: 6));
//   if (chapRes.statusCode >= 300) {
//     throw Exception("comick http error code : ${chapRes.statusCode}");
//   }
//   final chapData = jsonDecode(chapRes.body);
//   // print("--------------- ${chapRes.body.substring(0, 10)}");
//   List<dynamic> chapList = chapData["data"];

//   // print(chapList.length);

//   // chapList.sort((a,b) => b?["group_name"]?[0]?.toString().trim().toLowerCase() == "official" ? 1 : -1);

//   // print(chapList.length);
//   for (var jsonChapObj in chapList) {
//     String? chapNum = jsonChapObj?["chap"];

//     if (chapNumList.contains(chapNum)) {
//       continue;
//     } else {
//       chapNumList.add(chapNum ?? "");
//     }
//     String hid = jsonChapObj["hid"];
//     print("-----------hid---- $hid");
//     String title = "${chapNum ?? ""} ${jsonChapObj?["title"] ?? "NO TITLE"}";
//     print("----------title----- $title");
//     String? providerName = jsonChapObj?["group_name"]?[0];
//     print("---------providerName------ $providerName");
//     String? releaseDate =
//         jsonChapObj?["publish_at"] ?? jsonChapObj?["created_at"];
//     print("----------releaseDate----- $releaseDate");
//     // int? chapSortNum = int.tryParse(chapNum ?? "a");
//     var chapObj = ChapterObj(
//       chapUrl: hid,
//       chapName: title,
//       chapId: hid,
//       chapSortNum: sortNum,
//       // chapSortNum: chapSortNum ?? count,
//       NCId: url,
//       isDownloaded: false,
//       progress: 0,
//       scrapperId: id,
//       scrapperNCType: type,
//       providerName: providerName,
//       releaseDate: releaseDate == null ? null : DateTime.parse(releaseDate),
//     );

//     if (!(await db.doesCapExists(hid))) {
//       latestChapObjList.add(chapObj);
//     }

//     chapObjList.add(chapObj);
//     sortNum++;
//   }

//   db.insertChapterList(chapObjList);
// }

/*

popular: https://api.comick.fun/v1.0/search?sort=follow&limit={limit}&page={page}&tachiyomi=true
latest: https://api.comick.fun/v1.0/search?sort=uploaded&limit={limit}&page={page}&tachiyomi=true
search: https://api.comick.fun/v1.0/search?q={query}&limit=300&page=1&tachiyomi=true
filter search: https://api.comick.fun/v1.0/search?{filters}&limit={limit}&page={page}&tachiyomi=true

info: https://api.comick.fun/comic/{slugOrHid}?tachiyomi=true
cover: https://api.comick.fun/comic/{slugOrHid}/covers?tachiyomi=true

chap list: https://api.comick.fun/comic/{slugOrHid}/chapters?lang={lang}&tachiyomi=true&page={page}

pages of chap: https://api.comick.fun/chapter/{chapterHid}?tachiyomi=true

 */
