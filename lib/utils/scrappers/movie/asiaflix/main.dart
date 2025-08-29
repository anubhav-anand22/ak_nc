
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import '../../../models/scrapper_basic_obj.dart';
import '../../../enum/MainNCTypes.dart';
import '../../../abstract_class/Scrapper.dart';

class CN_Class implements Scrapper {
  static const String _id = "ASIAFLIX";
  static const String _baseUrl = "https://asiaflix.net";
  static const String _displayName = "Asiaflix";
  static const String _thumbnail =
      "$_baseUrl/assets/favicon-32x32.png";
  static MainNCTypes get _type => MainNCTypes.MOVIE;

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
  Future<List<Scrapper_basic_obj>> search(String query) async {
    final uri = Uri.parse(
      "$_baseUrl/search",
    ).replace(queryParameters: {'q': query});
    var res = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> items = document.querySelectorAll("div.max-w-screen-2xl > ul > li");

    List<Scrapper_basic_obj> scrappedItems = [];

    for (var item in items) {
      Element? imgEl = item.querySelector("img");
      Element? aEl = item.querySelector("a");
      Element? h3El = item.querySelector("h3");
      scrappedItems.add(
        Scrapper_basic_obj(
          name: h3El?.text ?? '',
          thumbnail: imgEl?.attributes["src"] ?? '',
          link: '$baseUrl${aEl!.attributes["href"]}',
          scrapperNCType: _type,
          scrapperId: _id,
          isRedirect: true,
        ),
      );
    }

    return scrappedItems;
  }
  
  @override
  Future<List<String>?> getImageUrls(String url) {
    // TODO: implement getImageUrls
    throw UnimplementedError();
  }
  
  @override
  Future<ScrapperInfoReturnObj> getInfoPageData(String url, bool isLatest) {
    // TODO: implement getInfoPageData
    throw UnimplementedError();
  }
  
  @override
  Future<List<Scrapper_basic_obj>> getLatest() {
    // TODO: implement getLatest
    throw UnimplementedError();
  }
  
  @override
  Future<(String?, List<String>?)> getNovelParas(String url, CancelToken? cancelToken) {
    // TODO: implement getNovelParas
    throw UnimplementedError();
  }
}
