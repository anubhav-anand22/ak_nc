import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:dio/dio.dart';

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
    required void Function() onCanceled,
    required CancelToken cancelToken,
  }) async {
    bool hasError = false;
    try {
      if (cancelToken.isCancelled) {
        onCanceled();
        return;
      }
      await scrappers[chapObj.scrapperNCType]?[chapObj.scrapperId]
          ?.getNovelParas(chapObj.chapUrl, cancelToken);
      if (cancelToken.isCancelled) {
        onCanceled();
        return;
      }
      await DatabaseProvider.appDatabase.setChapterDownloadState(
        chapObj.chapId,
        true,
      );
      if (cancelToken.isCancelled) {
        onCanceled();
        return;
      }
    } catch (e) {
      print(e);
      hasError = true;
      onDownloadError();
    } finally {
      if (!hasError) {
        if (cancelToken.isCancelled) {
          onCanceled();
        } else {
          onDownloadComplete();
        }
      }
    }
  }

  Future<void> delete({
    required ChapterObj chapObj,
    required dynamic Function() onDeleteDownloadComplete,
    required dynamic Function() onDeleteDownloadError,
  }) async {
    bool hasError = false;
    try {
      await DatabaseProvider.appDatabase.setChapterDownloadState(
        chapObj.chapId,
        false,
      );
      await DatabaseProvider.appDatabase.deleteNovelParaList(chapObj.chapUrl);
    } catch (e) {
      print(e);
      hasError = true;
      onDeleteDownloadError();
    } finally {
      if (!hasError) {
        onDeleteDownloadComplete();
      }
    }
  }
}
