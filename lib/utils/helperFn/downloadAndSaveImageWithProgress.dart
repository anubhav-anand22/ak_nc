import 'dart:io';
import 'package:ak_nc/utils/helperFn/downloadFileAndSaveToDisk.dart';
import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

Future<String> downloadAndSaveImageWithProgress({
  required String imageUrl,
  required void Function(int received, int total) onProgress,
  required CancelToken cancelToken,
  String? referer,
}) async {
  final filename = getFilteredFileName(imageUrl);
  final baseDir = await getApplicationDocumentsDirectory();
  final imgDirPath = '${baseDir.path}/imgFolder';
  final imgDir = Directory(imgDirPath);

  if (!(await imgDir.exists())) {
    await imgDir.create(recursive: true);
  }

  final imgFilePath = '${imgDir.path}/$filename';

  final imgFile = File(imgFilePath);

  if (await imgFile.exists()) {
    return imgFilePath;
  }

  // final baseDir = await getApplicationDocumentsDirectory();
  // final tmpImgDirPath = '${baseDir.path}/tmpImgFolder';
  // final dlImgDirPath = '${baseDir.path}/downloadImgFolder';

  // final tmpImgDir = Directory(tmpImgDirPath);
  // final dlImgDir = Directory(dlImgDirPath);

  // if (!(await tmpImgDir.exists())) {
  //   await tmpImgDir.create(recursive: true);
  // }
  // if (!(await dlImgDir.exists())) {
  //   await dlImgDir.create(recursive: true);
  // }

  // final tmpFilePath = '${tmpImgDir.path}/$filename';
  // final dlFilePath = '${dlImgDir.path}/$filename';

  // final tmpFile = File(tmpFilePath);
  // final dlFile = File(dlFilePath);

  // if(await tmpFile.exists()) {
  //   if(isDownload) {
  //     await tmpFile.rename(dlFilePath);
  //     return dlFilePath;
  //   } else {
  //     return tmpFilePath;
  //   }
  // }

  // if(await dlFile.exists()) {
  //   return dlFilePath;
  // }

  // final filePath = isDownload ? dlFilePath : tmpFilePath;

  try {
    // final response = await Dio().download(
    //   imageUrl,
    //   imgFilePath,
    //   onReceiveProgress: onProgress,
    //   cancelToken: cancelToken,
    // );

    // if ((response.statusCode ?? 400) < 300) {
    //   return imgFilePath;
    // } else {
    //   throw Exception("Failed to download image: ${response.statusCode}");
    // }
    final url = await downloadFileAndSaveToDisk(
      imgUrl: imageUrl,
      filePath: imgFilePath,
      cancelToken: cancelToken,
      onProgress: onProgress,
      referer: referer,
    );
    if (url == null) {
      throw Exception("No img url");
    } else {
      return imgFilePath;
    }
  } catch (e) {
    print("Download error: $e");
    rethrow;
  }
}
