import '../enum/MainNCTypes.dart';
import '../models/scrapper_basic_obj.dart';

abstract class Scrapper {
  String get scrapperId;
  MainNCTypes get type;
  Future<List<Scrapper_basic_obj>> getLatest();
  Future<List<Scrapper_basic_obj>> search(String query);
}
