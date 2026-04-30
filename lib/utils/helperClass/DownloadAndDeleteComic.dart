import 'dart:io';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/helperFn/downloadAndSaveImageWithProgress.dart';
import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class DownloadAndDeleteComic {
  // Private constructor
  DownloadAndDeleteComic._internal();

  // The single instance (created only once)
  static final DownloadAndDeleteComic _instance =
      DownloadAndDeleteComic._internal();

  // Factory constructor returns the same instance every time
  factory DownloadAndDeleteComic() {
    return _instance;
  }

  Future<void> download({
    required ChapterObj chapObj,
    required void Function() onDownloadComplete,
    required void Function(double progress) onDownloadProgress,
    required void Function() onDownloadError,
    required void Function() onCanceled,
    required CancelToken cancelToken,
  }) async {
    bool hasError = false;
    try {
      final list = await scrappers[chapObj.scrapperNCType]?[chapObj.scrapperId]
          ?.getImageUrls(chapObj.chapUrl);

      if (list == null || list.isEmpty) {
        throw Exception("No list");
      }

      double currentTotalProgress = 0;

      final totalImages = list.length;
      final totalBytes =
          totalImages * 100; // assuming per-image progress is 0–100
      var completedBytes = 0.0;

      for (int i = 0; i < list.length; i += 3) {
        if (cancelToken.isCancelled) {
          onCanceled();
          return;
        }
        final batch = list.sublist(
          i,
          (i + 3 > list.length) ? list.length : i + 3,
        );

        await Future.wait(
          batch.map((imgUrl) async {
            await downloadAndSaveImageWithProgress(
              imageUrl: imgUrl,
              onProgress: (received, total) {
                final imgProgress = (received / total) * 100;

                // Total progress = completed images + current image progress
                final cp = ((completedBytes + imgProgress) / totalBytes) * 100;

                if (cp >= currentTotalProgress) {
                  currentTotalProgress = cp;
                }

                onDownloadProgress(currentTotalProgress);
              },
              cancelToken: cancelToken,
            );
            completedBytes += 100;
          }),
        );
      }

      await DatabaseProvider.appDatabase.setChapterDownloadState(
        chapObj.chapId,
        cancelToken.isCancelled ? false : true,
      );
    } catch (e, st) {
      print("Download error: $e\n$st");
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
      final list = await scrappers[chapObj.scrapperNCType]?[chapObj.scrapperId]
          ?.getImageUrls(chapObj.chapUrl);

      if (list != null) {
        final baseDir = await getApplicationDocumentsDirectory();
        final imgDirPath = '${baseDir.path}/imgFolder';
        final imgDir = Directory(imgDirPath);

        final deletionTasks = <Future<void>>[];

        for (var imgUrl in list) {
          final filename = getFilteredFileName(imgUrl);
          final filePath = '${imgDir.path}/$filename';
          final file = File(filePath);

          // Delete without checking exists()
          deletionTasks.add(file.delete().catchError((_) {}));
        }

        await Future.wait(deletionTasks);
      }

      await DatabaseProvider.appDatabase.deleteImgList(chapObj.chapUrl);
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
