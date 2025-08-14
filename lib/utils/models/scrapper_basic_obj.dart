import '../enum/MainNCTypes.dart';

class Scrapper_basic_obj {
  final String name;
  final String thumbnail;
  final String link;
  final MainNCTypes scrapperNCType;
  final String scrapperId;
  final bool? isRedirect;

  Scrapper_basic_obj({
    required this.name,
    required this.thumbnail,
    required this.link,
    required this.scrapperNCType,
    required this.scrapperId,
    this.isRedirect,
  });
}
