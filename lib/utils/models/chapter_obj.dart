import 'package:ak_nc/utils/enum/MainNCTypes.dart';

class ChapterObj {
  final String NCId;
  final String chapUrl;
  final String chapName;
  final String chapId;
  final String scrapperId;
  final String? providerName;
  final MainNCTypes scrapperNCType;
  final int chapSortNum;
  final int progress;
  final bool isDownloaded;
  final DateTime? releaseDate;

  ChapterObj({
    required this.NCId,
    required this.chapUrl,
    required this.chapName,
    required this.chapId,
    required this.scrapperId,
    required this.providerName,
    required this.scrapperNCType,
    required this.chapSortNum,
    required this.progress,
    required this.isDownloaded,
    required this.releaseDate,
  });
}
