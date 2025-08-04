import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';

class ExportData {
  final List<NCObj> ncObjList;
  final List<ChapterObj> chapterObjList;
  final int version;

  ExportData({
    required this.ncObjList,
    required this.chapterObjList,
    required this.version,
  });

  factory ExportData.fromJson(Map<String, dynamic> json) {
    return ExportData(
      ncObjList: (json['ncObjList'] as List<dynamic>)
          .map((item) => NCObj.fromJson(item))
          .toList(),
      chapterObjList: (json['chapterObjList'] as List<dynamic>)
          .map((item) => ChapterObj.fromJson(item))
          .toList(),
      version: json['version'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ncObjList': ncObjList.map((obj) => obj.toJson()).toList(),
      'chapterObjList': chapterObjList.map((obj) => obj.toJson()).toList(),
      'version': version,
    };
  }
}