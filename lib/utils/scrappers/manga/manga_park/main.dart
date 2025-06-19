import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import '../../../models/scrapper_basic_obj.dart';
import '../../../enum/MainNCTypes.dart';
import '../../../abstract_class/Scrapper.dart';

class CN_Class implements Scrapper {
  static const String _id = "MANGA_PARK";
  static const String _baseUrl = "https://mangapark.io";

  static final CN_Class _instance = CN_Class._internal();

  factory CN_Class() => _instance;

  CN_Class._internal();

  @override
  String get scrapperId => _id;

  @override
  MainNCTypes get type => MainNCTypes.COMIC;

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
          scrapperNCType: MainNCTypes.COMIC,
          scrapperId: _id,
        ),
      );
    }

    return scrappedItems;
  }

  @override
  Future<List<Scrapper_basic_obj>> search(String query) async {
    final uri = Uri.parse("https://mangapark.io/search").replace(queryParameters: {
      'word': query
    });
    var res = await http.get(uri);

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    Document document = html_parser.parse(res.body);

    List<Element> items = document.querySelectorAll(
      "main div.grid div.pb-5",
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
          scrapperNCType: MainNCTypes.COMIC,
          scrapperId: _id,
        ),
      );
    }

    return scrappedItems;
  }
}
