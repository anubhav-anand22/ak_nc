class NCSortAndFilter {
  String sortBy;
  bool sortOrderAce;
  bool showComic;
  bool showNovel;

  NCSortAndFilter({
    required this.sortBy,
    this.showComic = true,
    this.showNovel = true,
    this.sortOrderAce = true,
  });

  NCSortAndFilter copyWith({
    String? sortBy,
    bool? showComic,
    bool? showNovel,
    bool? sortOrderAce,
  }) {
    return NCSortAndFilter(
      sortBy: sortBy ?? this.sortBy,
      showComic: showComic ?? this.showComic,
      showNovel: showNovel ?? this.showNovel,
      sortOrderAce: sortOrderAce ?? this.sortOrderAce,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sortBy': sortBy,
      'sortOrderAce': sortOrderAce,
      'showComic': showComic,
      'showNovel': showNovel,
    };
  }

  factory NCSortAndFilter.fromJson(Map<String, dynamic> json) {
    return NCSortAndFilter(
      sortBy: json['sortBy'] ?? 'Name',
      sortOrderAce: json['sortOrderAce'] ?? true,
      showComic: json['showComic'] ?? true,
      showNovel: json['showNovel'] ?? true,
    );
  }
}
