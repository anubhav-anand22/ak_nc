import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';

class ScrapperInfoReturnObj {
  final NCObj ncObj;
  final List<ChapterObj> chapObjList;

  ScrapperInfoReturnObj({required this.ncObj, required this.chapObjList});
}
