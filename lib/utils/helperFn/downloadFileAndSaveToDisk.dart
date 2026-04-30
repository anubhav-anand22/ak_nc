import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

/// Downloads a file with progress and cancel support
Future<String?> downloadFileAndSaveToDisk({
  required String imgUrl,
  required String filePath,
  required CancelToken cancelToken,
  void Function(int r, int t)? onProgress,
  String? referer,
}) async {
  final client = http.Client();
  try {
    final request = http.Request('GET', Uri.parse(imgUrl));

    if (referer != null) {
      request.headers["Referer"] = referer;
    }

    final response = await client.send(request);

    if (response.statusCode >= 300) {
      throw HttpException('Failed to download file', uri: Uri.parse(imgUrl));
    }

    final total = response.contentLength ?? 0;
    int received = 0;

    final file = File(filePath);
    final sink = file.openWrite();

    try {
      await for (final chunk in response.stream) {
        if (cancelToken.isCancelled) {
          await sink.close();
          await file.delete(); // cleanup
          throw Exception("Download cancelled");
        }

        received += chunk.length;
        sink.add(chunk);

        if (total != 0 && onProgress != null) {
          onProgress(received, total);
        }
      }
      return filePath;
    } finally {
      await sink.close();
    }
  } finally {
    client.close();
  }
}
