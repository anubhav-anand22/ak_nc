enum MainNCTypes { NOVEL, COMIC, MOVIE }

MainNCTypes mainNCTypeFromJson(String value) =>
    MainNCTypes.values.firstWhere((e) => e.toString().split('.').last == value);

String mainNCTypeToJson(MainNCTypes type) => type.toString().split('.').last;
