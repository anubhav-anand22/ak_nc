import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';

class DownloadAndDeleteNovel {
  // Private constructor
  DownloadAndDeleteNovel._internal();

  // The single instance (created only once)
  static final DownloadAndDeleteNovel _instance =
      DownloadAndDeleteNovel._internal();

  // Factory constructor returns the same instance every time
  factory DownloadAndDeleteNovel() {
    return _instance;
  }

  Future<void> download({
    required ChapterObj chapObj,
    required dynamic Function() onDownloadComplete,
    required dynamic Function(double progress) onDownloadProgress,
    required dynamic Function() onDownloadError,
  }) async {
    try {
      await scrappers[chapObj.scrapperNCType]?[chapObj.scrapperId]
          ?.getNovelParas(chapObj.chapUrl);
      await DatabaseProvider.appDatabase.setChapterDownloadState(
        chapObj.chapId,
        true,
      );
    } catch (e) {
      print(e);
      onDownloadError();
    } finally {
      onDownloadComplete();
    }
  }

  Future<void> delete({
    required ChapterObj chapObj,
    required dynamic Function() onDeleteDownloadComplete,
    required dynamic Function() onDeleteDownloadError,
  }) async {
    try {
      await DatabaseProvider.appDatabase.setChapterDownloadState(
        chapObj.chapId,
        false,
      );
      await DatabaseProvider.appDatabase.deleteNovelParaList(chapObj.chapUrl);
    } catch (e) {
      print(e);
      onDeleteDownloadError();
    } finally {
      onDeleteDownloadComplete();
    }
  }
}
