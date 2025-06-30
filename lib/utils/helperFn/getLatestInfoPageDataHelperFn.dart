import 'package:ak_nc/db/mainDb.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/enum/NCStatus.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

Future<ScrapperInfoReturnObj> getLatestInfoPageDataHelperFn(
  bool isLatest,
  String url,
  String _baseUrl,
  String _id,
  MainNCTypes _type,
  DateTime now,
  NCObj? ncDbObj,
  AppDatabase db,
) async {
  print('--------------------------------- getting date 2 isLatest: $isLatest');
  final uri = Uri.parse(url);
  var res = await http.get(uri, headers: {'Cookie': 'nsfw=2;'});

  print(res.statusCode);

  if (res.statusCode >= 300) {
    throw Exception("Manga park http error code : ${res.statusCode}");
  }

  Document document = html_parser.parse(res.body);

  Element? imgEl = document.querySelector("img");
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

  NCObj ncObj = NCObj(
    NCId: url,
    NCInfoPageLink: url,
    thumbnail: "$_baseUrl${imgEl?.attributes["src"] ?? ''}",
    title: imgEl?.attributes["alt"] ?? '',
    description: descEl?.text ?? "",
    scrapperId: _id,
    author: author,
    tags: tags,
    scrapperNCType: _type,
    status: status,
    lastReadChapId: ncDbObj?.lastReadChapId,
    createdAt: ncDbObj?.createdAt ?? now,
    updatedAt: ncDbObj?.updatedAt ?? now,
    lastReadAt: ncDbObj?.lastReadAt ?? now,
    isFav: ncDbObj?.isFav ?? false,
  );

  db.insertNC(ncObj);

  int chapSortNumMut = chapElList.length;

  List<ChapterObj> chapObjList = [];

  for (var chapEl in chapElList) {
    Element? aEl = chapEl.querySelector("a");

    String chapUrl = '$_baseUrl${aEl?.attributes['href']}';
    String chapName = aEl?.text ?? "";
    String chapId = chapUrl.split("/").last;
    String? providerName = chapEl
        .querySelector('div[q\\:key="0L_1"] a span')
        ?.text;
    String? releaseDateTxt = chapEl
        .querySelector('time[q\\:key="ST_1"]')
        ?.attributes["data-time"];
    int chapSortNum = chapSortNumMut;
    chapSortNumMut--;
    DateTime? releaseDate;

    if (releaseDateTxt != null) {
      int epochMillis = int.parse(releaseDateTxt);

      releaseDate = DateTime.fromMillisecondsSinceEpoch(epochMillis);
    }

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
        providerName: providerName,
        releaseDate: releaseDate,
      ),
    );
  }

  db.insertChapterList(chapObjList);

  return ScrapperInfoReturnObj(chapObjList: chapObjList, ncObj: ncObj);
}
