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

  factory ChapterObj.fromJson(Map<String, dynamic> json) {
    return ChapterObj(
      NCId: json['NCId'],
      chapUrl: json['chapUrl'],
      chapName: json['chapName'],
      chapId: json['chapId'],
      scrapperId: json['scrapperId'],
      providerName: json['providerName'],
      scrapperNCType: MainNCTypes.values[json['scrapperNCType']],
      chapSortNum: json['chapSortNum'],
      progress: json['progress'],
      isDownloaded: json['isDownloaded'],
      releaseDate: json['releaseDate'] != null
          ? DateTime.parse(json['releaseDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'NCId': NCId,
      'chapUrl': chapUrl,
      'chapName': chapName,
      'chapId': chapId,
      'scrapperId': scrapperId,
      'providerName': providerName,
      'scrapperNCType': scrapperNCType.index,
      'chapSortNum': chapSortNum,
      'progress': progress,
      'isDownloaded': isDownloaded,
      'releaseDate': releaseDate?.toIso8601String(),
    };
  }

  ChapterObj copyWith({
    String? NCId,
    String? chapUrl,
    String? chapName,
    String? chapId,
    String? scrapperId,
    String? providerName,
    MainNCTypes? scrapperNCType,
    int? chapSortNum,
    int? progress,
    bool? isDownloaded,
    DateTime? releaseDate,
  }) {
    return ChapterObj(
      NCId: NCId ?? this.NCId,
      chapUrl: chapUrl ?? this.chapUrl,
      chapName: chapName ?? this.chapName,
      chapId: chapId ?? this.chapId,
      scrapperId: scrapperId ?? this.scrapperId,
      providerName: providerName ?? this.providerName,
      scrapperNCType: scrapperNCType ?? this.scrapperNCType,
      chapSortNum: chapSortNum ?? this.chapSortNum,
      progress: progress ?? this.progress,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      releaseDate: releaseDate ?? this.releaseDate,
    );
  }
}
