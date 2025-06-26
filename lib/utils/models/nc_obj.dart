import 'package:ak_nc/utils/enum/MainNCTypes.dart';

class NCObj {
  final String NCId;
  final String NCInfoPageLink;
  final String thumbnail;
  final String title;
  final String description;
  final String scrapperId;
  final MainNCTypes scrapperNCType;
  final String? lastReadChapId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastReadAt;
  final bool isFav;

  NCObj({
    required this.NCId,
    required this.NCInfoPageLink,
    required this.thumbnail,
    required this.title,
    required this.description,
    required this.scrapperId,
    required this.scrapperNCType,
    required this.lastReadChapId,
    required this.createdAt,
    required this.updatedAt,
    required this.lastReadAt,
    required this.isFav,
  });
}
//a.split(";").map(e => `required this.${e.split(" ").at(-1)},`).join(" ")