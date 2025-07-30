import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';

class ScrapperInfoReturnObj {
  final NCObj ncObj;
  final List<ChapterObj> chapObjList;
  final List<ChapterObj> latestChaps;

  ScrapperInfoReturnObj({required this.ncObj, required this.chapObjList, required this.latestChaps});
}
