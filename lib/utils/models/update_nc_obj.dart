import 'package:ak_nc/utils/enum/MainNCTypes.dart';

class UpdateNcObj {
  final int position;
  final String NCId;
  final String NCInfoPageLink;
  final String thumbnail;
  final String title;
  final String scrapperId;
  final MainNCTypes scrapperNCType;
  final List<UpdateChapObj> newChapList;
  final DateTime createdAt;

  UpdateNcObj(
    this.position,
    this.NCId,
    this.NCInfoPageLink,
    this.thumbnail,
    this.title,
    this.scrapperId,
    this.scrapperNCType,
    this.newChapList,
    this.createdAt,
  );

  factory UpdateNcObj.fromJson(Map<String, dynamic> json) {
    return UpdateNcObj(
      json['position'] as int,
      json['NCId'] as String,
      json['NCInfoPageLink'] as String,
      json['thumbnail'] as String,
      json['title'] as String,
      json['scrapperId'] as String,
      mainNCTypeFromJson(json['scrapperNCType'] as String),
      (json['newChapList'] as List<dynamic>)
          .map((e) => UpdateChapObj.fromJson(e as Map<String, dynamic>))
          .toList(),
      DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position': position,
      'NCId': NCId,
      'NCInfoPageLink': NCInfoPageLink,
      'thumbnail': thumbnail,
      'title': title,
      'scrapperId': scrapperId,
      'scrapperNCType': mainNCTypeToJson(scrapperNCType),
      'newChapList': newChapList.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class UpdateChapObj {
  final String chapId;
  final String chapName;

  UpdateChapObj(this.chapId, this.chapName);

  factory UpdateChapObj.fromJson(Map<String, dynamic> json) {
    return UpdateChapObj(json['chapId'] as String, json['chapName'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'chapId': chapId, 'chapName': chapName};
  }
}
