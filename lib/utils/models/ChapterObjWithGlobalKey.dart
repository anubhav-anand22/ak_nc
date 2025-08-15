import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:flutter/widgets.dart';

class ChapterObjWithGlobalKey<T extends State<StatefulWidget>> {
  final ChapterObj chapObj;
  final GlobalKey<T> globalKey;

  ChapterObjWithGlobalKey({required this.chapObj, required this.globalKey});
}
