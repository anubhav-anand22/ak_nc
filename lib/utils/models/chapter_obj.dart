import 'package:ak_nc/utils/enum/MainNCTypes.dart';

class ChapterObj {
  final String NCId;
  final String chapUrl;
  final String chapName;
  final String chapId;
  final String scrapperId;
  final MainNCTypes scrapperNCType;
  final int chapSortNum;
  final int progress;
  final bool isDownloaded;

  ChapterObj({
    required this.NCId,
    required this.chapUrl,
    required this.chapName,
    required this.chapId,
    required this.scrapperId,
    required this.scrapperNCType,
    required this.chapSortNum,
    required this.progress,
    required this.isDownloaded,
  });
}
