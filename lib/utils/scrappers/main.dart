import '../enum/MainNCTypes.dart';
import '../abstract_class/Scrapper.dart';

import './manga/manga_park/main.dart' as MangaPark;

final MangaParkClassInstance = MangaPark.CN_Class();

final Map<MainNCTypes, List<Scrapper>> scrappersArr = {
  MainNCTypes.NOVEL: [],
  MainNCTypes.COMIC: [MangaParkClassInstance],
};

final Map<MainNCTypes, Map<String, Scrapper>> scrappers = {
  MainNCTypes.NOVEL: {},
  MainNCTypes.COMIC: {MangaParkClassInstance.scrapperId: MangaParkClassInstance},
};
