import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:dio/dio.dart';

import '../enum/MainNCTypes.dart';
import '../models/scrapper_basic_obj.dart';

abstract class Scrapper {
  String get baseUrl;
  String get thumbnail;
  String get scrapperId;
  String get scrapperDisplayName;
  MainNCTypes get type;
  Future<List<Scrapper_basic_obj>> getLatest();
  Future<List<Scrapper_basic_obj>> search(String query);
  Future<ScrapperInfoReturnObj> getInfoPageData(String url, bool isLatest);
  Future<List<String>?> getImageUrls(String url);
  Future<(String?, List<String>?)> getNovelParas(String url, CancelToken? cancelToken);
}
