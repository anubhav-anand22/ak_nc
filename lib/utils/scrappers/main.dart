import '../enum/MainNCTypes.dart';
import '../abstract_class/Scrapper.dart';

//MANGA
import './manga/manga_park/main.dart' as MangaPark;

//NOVEL
import 'novel/read_novel_full/main.dart' as ReadNovelFull;

//MANGA
final MangaParkClassInstance = MangaPark.CN_Class();

//NOVEL
final ReadNovelFullClassInstance = ReadNovelFull.CN_Class();

final Map<MainNCTypes, List<Scrapper>> scrappersArr = {
  MainNCTypes.NOVEL: [ReadNovelFullClassInstance],
  MainNCTypes.COMIC: [MangaParkClassInstance],
};

final Map<MainNCTypes, Map<String, Scrapper>> scrappers = {
  MainNCTypes.NOVEL: {
    ReadNovelFullClassInstance.scrapperId: ReadNovelFullClassInstance,
  },
  MainNCTypes.COMIC: {
    MangaParkClassInstance.scrapperId: MangaParkClassInstance,
  },
};
