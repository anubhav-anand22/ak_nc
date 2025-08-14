import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

Future<void> requestStoragePermission() async {
  // For Android 11+ (API 30 and above) → MANAGE_EXTERNAL_STORAGE
  if (Platform.isAndroid && (await _androidVersion()) >= 30) {
    if (await Permission.manageExternalStorage.isGranted) {
      return;
    }

    final result = await Permission.manageExternalStorage.request();
    if (result.isGranted) {
      return;
    } else if (result.isPermanentlyDenied) {
      await openAppSettings();
    }
    return;
  }

  // For Android 10 and below → READ/WRITE_EXTERNAL_STORAGE
  if (await Permission.storage.isGranted) {
    return;
  }

  final result = await Permission.storage.request();
  if (result.isGranted) {
    return;
  } else if (result.isPermanentlyDenied) {
    await openAppSettings();
  }
}

/// Helper to get Android SDK version
Future<int> _androidVersion() async {
  final version = Platform.operatingSystemVersion; // e.g. "Android 13 (SDK 33)"
  final match = RegExp(r'SDK (\d+)').firstMatch(version);
  if (match != null) {
    return int.tryParse(match.group(1) ?? '') ?? 0;
  }
  return 0;
}
