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
  static const String _id = "VIDNAIJA";
  static const String _baseUrl = "https://www.vidnaija.com.ng/";
  static const String _displayName = "Vid Naija";
  static const String _thumbnail = "$_baseUrl/logo.png";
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
      "https://vidback-five.vercel.app/homesearch/${Uri.encodeQueryComponent(query)}",
    );
    var res = await http.get(uri).timeout(const Duration(seconds: 10));

    print(res.statusCode);

    if (res.statusCode >= 300) {
      throw Exception("Manga park http error code : ${res.statusCode}");
    }

    Map<String, dynamic> jsonMap = jsonDecode(res.body);

    List<dynamic> dataList = jsonMap["data"];

    List<Scrapper_basic_obj> scrappedItems = [];

    for (var item in dataList) {
      scrappedItems.add(
        Scrapper_basic_obj(
          name: item["title"] ?? '',
          thumbnail: 'data:image/gif;base64,R0lGODlhAQABAPAAAP///wAAACH5BAAAAAAALAAAAAABAAEAAAICRAEAOw==',
          link: "$baseUrl/showcase/${item["_id"]}/1",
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
  Future<(String?, List<String>?)> getNovelParas(
    String url,
    CancelToken? cancelToken,
  ) {
    // TODO: implement getNovelParas
    throw UnimplementedError();
  }
}
