import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/enum/NCStatus.dart';

class NCObj {
  final String NCId;
  final String NCInfoPageLink;
  final String thumbnail;
  final String title;
  final String description;
  final String scrapperId;
  final String? author;
  final String? tags;
  final MainNCTypes scrapperNCType;
  final NCStatus? status;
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
    required this.author,
    required this.tags,
    required this.scrapperNCType,
    required this.status,
    required this.lastReadChapId,
    required this.createdAt,
    required this.updatedAt,
    required this.lastReadAt,
    required this.isFav,
  });
}
//a.split(";").map(e => `required this.${e.split(" ").at(-1)},`).join(" ")