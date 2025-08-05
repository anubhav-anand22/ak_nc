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

  factory NCObj.fromJson(Map<String, dynamic> json) {
    return NCObj(
      NCId: json['NCId'],
      NCInfoPageLink: json['NCInfoPageLink'],
      thumbnail: json['thumbnail'],
      title: json['title'],
      description: json['description'],
      scrapperId: json['scrapperId'],
      author: json['author'],
      tags: json['tags'],
      scrapperNCType: MainNCTypes.values[json['scrapperNCType']],
      status: json['status'] != null ? NCStatus.values[json['status']] : null,
      lastReadChapId: json['lastReadChapId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      lastReadAt: DateTime.parse(json['lastReadAt']),
      isFav: json['isFav'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'NCId': NCId,
      'NCInfoPageLink': NCInfoPageLink,
      'thumbnail': thumbnail,
      'title': title,
      'description': description,
      'scrapperId': scrapperId,
      'author': author,
      'tags': tags,
      'scrapperNCType': scrapperNCType.index,
      'status': status?.index,
      'lastReadChapId': lastReadChapId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastReadAt': lastReadAt.toIso8601String(),
      'isFav': isFav,
    };
  }

  NCObj copyWith({
    String? NCId,
    String? NCInfoPageLink,
    String? thumbnail,
    String? title,
    String? description,
    String? scrapperId,
    String? author,
    String? tags,
    MainNCTypes? scrapperNCType,
    NCStatus? status,
    String? lastReadChapId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastReadAt,
    bool? isFav,
  }) {
    return NCObj(
      NCId: NCId ?? this.NCId,
      NCInfoPageLink: NCInfoPageLink ?? this.NCInfoPageLink,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
      isFav: isFav ?? this.isFav,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      lastReadChapId: lastReadChapId ?? this.lastReadChapId,
      scrapperId: scrapperId ?? this.scrapperId,
      scrapperNCType: scrapperNCType ?? this.scrapperNCType,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      thumbnail: thumbnail ?? this.thumbnail,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
//a.split(";").map(e => `required this.${e.split(" ").at(-1)},`).join(" ")