import '../enum/MainNCTypes.dart';
import '../abstract_class/Scrapper.dart';

//MANGA
import './manga/manga_park/main.dart' as MangaPark;
import './manga/comick/main.dart' as Comick;

//NOVEL
import 'novel/read_novel_full/main.dart' as ReadNovelFull;
import 'novel/novel_bin/main.dart' as NovelBin;

//MOVIE
import 'movie/hdhub4u/main.dart' as Hdhub4u;
import 'movie/mkvcinemas/main.dart' as MkvCinemas;
import 'movie/vidnaija/main.dart' as VidNaija;

//MANGA
final MangaParkClassInstance = MangaPark.CN_Class();
final ComickClassInstance = Comick.CN_Class();

//NOVEL
final ReadNovelFullClassInstance = ReadNovelFull.CN_Class();
final NovelBinClassInstance = NovelBin.CN_Class();

//MOVIE
final Hdhub4uClassInstance = Hdhub4u.CN_Class();
final MkvCinemasClassInstance = MkvCinemas.CN_Class();
final VidNaijaClassInstance = VidNaija.CN_Class();

final Map<MainNCTypes, List<Scrapper>> scrappersArr = {
  MainNCTypes.NOVEL: [ReadNovelFullClassInstance, NovelBinClassInstance],
  MainNCTypes.COMIC: [MangaParkClassInstance, ComickClassInstance],
  MainNCTypes.MOVIE: [
    Hdhub4uClassInstance,
    MkvCinemasClassInstance,
    VidNaijaClassInstance,
  ],
};

final Map<MainNCTypes, Map<String, Scrapper>> scrappers = {
  MainNCTypes.NOVEL: {
    ReadNovelFullClassInstance.scrapperId: ReadNovelFullClassInstance,
    NovelBinClassInstance.scrapperId: NovelBinClassInstance,
  },
  MainNCTypes.COMIC: {
    MangaParkClassInstance.scrapperId: MangaParkClassInstance,
    ComickClassInstance.scrapperId: ComickClassInstance,
  },
  MainNCTypes.MOVIE: {
    Hdhub4uClassInstance.scrapperId: Hdhub4uClassInstance,
    MkvCinemasClassInstance.scrapperId: MkvCinemasClassInstance,
    VidNaijaClassInstance.scrapperId: VidNaijaClassInstance,
  },
};
