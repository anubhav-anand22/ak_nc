import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

Future<String> downloadAndSaveImageWithProgress({
  required String imageUrl,
  required String filename,
  bool isDownload = false,
  required void Function(int received, int total) onProgress,
  required CancelToken cancelToken,
}) async {
  final baseDir = await getApplicationDocumentsDirectory();
  final tmpImgDirPath = '${baseDir.path}/tmpImgFolder';
  final dlImgDirPath = '${baseDir.path}/downloadImgFolder';

  final tmpImgDir = Directory(tmpImgDirPath);
  final dlImgDir = Directory(dlImgDirPath);

  if (!(await tmpImgDir.exists())) {
    await tmpImgDir.create(recursive: true);
  }
  if (!(await dlImgDir.exists())) {
    await dlImgDir.create(recursive: true);
  }

  final tmpFilePath = '${tmpImgDir.path}/$filename';
  final dlFilePath = '${dlImgDir.path}/$filename';

  final tmpFile = File(tmpFilePath);
  final dlFile = File(dlFilePath);

  if(await tmpFile.exists()) {
    if(isDownload) {
      await tmpFile.rename(dlFilePath);
      return dlFilePath;
    } else {
      return tmpFilePath;
    }
  }

  if(await dlFile.exists()) {
    // if(!isDownload) {
    //   await dlFile.rename(tmpFilePath);
    //   return tmpFilePath;
    // } else {
    //   return dlFilePath;
    // }
    return dlFilePath;
  }

  final filePath = isDownload ? dlFilePath : tmpFilePath;

  //------------------------------------------------------

  // final imgDir = Directory(
  //   '${baseDir.path}/${isDownload ? "downloadImgFolder" : "tmpImgFolder"}',
  // );

  // // Create the tmpImg folder if it doesn't exist
  // if (!(await imgDir.exists())) {
  //   await imgDir.create(recursive: true);
  // }

  // final filePath = '${imgDir.path}/$filename';
  // final file = File(filePath);

  // // If already downloaded, return the path
  // if (await file.exists()) return filePath;

  try {
    final response = await Dio().download(
      imageUrl,
      filePath,
      onReceiveProgress: onProgress,
      cancelToken: cancelToken,
    );

    if ((response.statusCode ?? 400) < 300) {
      return filePath;
    } else {
      throw Exception("Failed to download image: ${response.statusCode}");
    }
  } catch (e) {
    print("Download error: $e");
    rethrow;
  }
}
