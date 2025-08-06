class NCSortAndFilter {
  String sortBy;
  bool sortOrderAce;
  bool showComic;
  bool showNovel;
  int columnNum;

  NCSortAndFilter({
    required this.sortBy,
    this.showComic = true,
    this.showNovel = true,
    this.sortOrderAce = true,
    this.columnNum = 3,
  });

  NCSortAndFilter copyWith({
    String? sortBy,
    bool? showComic,
    bool? showNovel,
    bool? sortOrderAce,
    int? columnNum,
  }) {
    return NCSortAndFilter(
      sortBy: sortBy ?? this.sortBy,
      showComic: showComic ?? this.showComic,
      showNovel: showNovel ?? this.showNovel,
      sortOrderAce: sortOrderAce ?? this.sortOrderAce,
      columnNum: columnNum ?? this.columnNum,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sortBy': sortBy,
      'sortOrderAce': sortOrderAce,
      'showComic': showComic,
      'showNovel': showNovel,
      'columnNum': columnNum,
    };
  }

  factory NCSortAndFilter.fromJson(Map<String, dynamic> json) {
    return NCSortAndFilter(
      sortBy: json['sortBy'] ?? 'Name',
      sortOrderAce: json['sortOrderAce'] ?? true,
      showComic: json['showComic'] ?? true,
      showNovel: json['showNovel'] ?? true,
      columnNum: json['columnNum'] ?? 3,
    );
  }
}
