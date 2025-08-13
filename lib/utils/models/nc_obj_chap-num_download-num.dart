import 'package:ak_nc/utils/models/nc_obj.dart';

class NCObjChapNumDownloadNum {
  final int chapNum;
  final int downloadChapNum;
  final int yetToReadChapNum;
  final NCObj ncObj;

  NCObjChapNumDownloadNum({
    required this.chapNum,
    required this.downloadChapNum,
    required this.yetToReadChapNum,
    required this.ncObj,
  });
}
