import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

Future<void> copyToPictures(String sourcePath, String filename) async {
  if (await Permission.storage.isDenied) {
    await Permission.storage.request();
  }

  // Android 13+ specific
  if (await Permission.photos.isDenied) {
    await Permission.photos.request();
  }

  final sourceFile = File(sourcePath);

  if (!await sourceFile.exists()) {
    throw Exception("Source file does not exist: $sourcePath");
  }

  // 2. Get Android Pictures directory
  final picturesDir = Directory("/storage/emulated/0/Pictures");
  if (!await picturesDir.exists()) {
    await picturesDir.create(recursive: true);
  }

  // 3. Create destination path
  final destPath = p.join(picturesDir.path, filename);

  // 4. Copy the file
  await sourceFile.copy(destPath);

  print("Copied file to: $destPath");
}
