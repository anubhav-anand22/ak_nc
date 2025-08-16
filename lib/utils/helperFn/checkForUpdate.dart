import 'dart:convert';
import 'dart:io';

import 'package:ak_nc/screens/update_screen.dart';
import 'package:ak_nc/utils/helperFn/downloadFileAndSaveToDisk.dart';
import 'package:ak_nc/utils/helperFn/requestNotificationPermission.dart';
import 'package:ak_nc/utils/helperFn/requestStoragePermission.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void checkForUpdate({
  required BuildContext ctx,
  checkForUserNoAskPreference = true,
  showAdditionalBtnOnDownloadPopUp = false,
}) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  print("checking for update");

  if (checkForUserNoAskPreference) {
    bool? a = prefs.getBool("ASK_FOR_UPDATE_AGAIN");
    print("a: $a");
    print("a: ${a == false}");
    if (a == false) {
      return;
    }
  }

  final (String? newAppVersion, String? apkUrl) =
      await getNewAppVersionAndUrl();

  print("app v: $newAppVersion");
  print("app url: $apkUrl");

  if (newAppVersion == null || apkUrl == null) return;

  final info = await PackageInfo.fromPlatform();

  print("info $info");

  final currentAppVersion = info.version;

  print("current version $currentAppVersion");

  final compared = compareVersions(currentAppVersion, newAppVersion);

  print("compare $compared");

  if (compared != -1) return;

  print("showing dialog");

  final download = await showConfirmationDialog(
    context: ctx,
    title: "Update",
    subTitle:
        "New version is avalable. Do you want to download the version $newAppVersion?",
    confirmBtnTxt: "Download",
    additionalBtnTxt: showAdditionalBtnOnDownloadPopUp
        ? "Don't ask again"
        : null,
  );

  print("dialog result $download");

  if (download == null) {
    prefs.setBool("ASK_FOR_UPDATE_AGAIN", false);
    return;
  }

  if (download == false) return;

  // if (await Permission.manageExternalStorage.isGranted) {
  // } else {
  //   final result = await Permission.manageExternalStorage.request();
  //   if (result.isGranted) {
  //   } else if (result.isPermanentlyDenied) {
  //     await openAppSettings(); // User must enable manually
  //   } else {
  //     return;
  //   }
  // }

  await requestStoragePermission();

  await requestNotificationPermission();
  await showProgressNotification(max: 1, progress: 0, indeterminate: true);

  final dir = await getExternalStorageDirectory();
  await deleteAllApkFiles(dir);
  final filePath = '${dir!.path}/app-release-$newAppVersion.apk';
  final cancelToken = CancelToken();

  flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.initialize(
        const AndroidInitializationSettings('ic_launcher'),
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.actionId == 'cancel_download') {
            cancelToken.cancel("User cancelled download");
          }
        },
      );

  await downloadFileAndSaveToDisk(
    imgUrl: apkUrl,
    filePath: filePath,
    cancelToken: cancelToken,
    onProgress: (received, total) async {
      if (total != -1) {
        double progress = (received / total) * 100;
        print("Progress: ${progress.toStringAsFixed(2)}%");
        await showProgressNotification(
          max: total,
          progress: received,
          indeterminate: false,
        );
      }
    },
  );

  await flutterLocalNotificationsPlugin.cancel(2);

  if (cancelToken.isCancelled) return;

  // final dio = Dio();
  // final response = await dio.get<Uint8List>(
  //   apkUrl,
  //   options: Options(
  //     responseType: ResponseType.bytes, // important for getting bodyBytes
  //   ),
  //   onReceiveProgress: (received, total) async {
  //     if (total != -1) {
  //       double progress = (received / total) * 100;
  //       print("Progress: ${progress.toStringAsFixed(2)}%");
  //       await showProgressNotification(
  //         max: total,
  //         progress: received,
  //         indeterminate: false,
  //       );
  //     }
  //   },
  // );

  // final response = await http.get(Uri.parse(apkUrl));
  // if (response.statusCode != 200) {
  //   debugPrint("Failed to download APK");
  //   return;
  // }

  // Get Downloads directory
  // final file = File(filePath);
  // await file.writeAsBytes(response.data!);
  debugPrint("APK saved to $filePath");

  final shouldInstall = await showConfirmationDialog(
    context: ctx,
    title: "Install",
    subTitle:
        "Downloaded new app at $filePath. Do you want to install the app?",
    confirmBtnTxt: "Install",
  );

  if (shouldInstall == false) return;

  const platform = MethodChannel('com.yourdomain.install_permission');

  bool canInstall = await canInstallUnknownApps(platform);

  if (canInstall == false) {
    openInstallPermissionSettings();
  }

  installApk(filePath, platform);

  // final intent = AndroidIntent(
  //   action: 'action_view',
  //   data: Uri.file(filePath).toString(),
  //   type: 'application/vnd.android.package-archive',
  //   flags: <int>[0x10000000],
  // );
  // await intent.launch();
}

Future<void> deleteAllApkFiles(Directory? dir) async {
  try {
    // final dir = await getExternalStorageDirectory();

    if (dir == null) {
      return;
    }

    final apkFiles = dir
        .listSync(recursive: false)
        .where((file) => file is File && file.path.endsWith('.apk'));

    for (var file in apkFiles) {
      try {
        await File(file.path).delete();
      } catch (e) {
        print('Failed to delete ${file.path}: $e');
      }
    }
  } catch (e) {
    print('Error while deleting APK files: $e');
  }
}

void openInstallPermissionSettings() {
  final intent = AndroidIntent(
    action: 'android.settings.MANAGE_UNKNOWN_APP_SOURCES',
    data: 'package:com.example.ak_nc',
  );
  intent.launch();
}

Future<bool> canInstallUnknownApps(MethodChannel platform) async {
  try {
    final result = await platform.invokeMethod<bool>('canInstallPackages');
    return result ?? false;
  } on PlatformException catch (e) {
    print("Error checking install permission: $e");
    return false;
  }
}

Future<void> installApk(String filePath, MethodChannel platform) async {
  try {
    final result = await platform.invokeMethod('installApk', {
      'filePath': filePath,
    });
  } on PlatformException catch (e) {
    print('Failed to trigger install: ${e.message}');
  }
}

int compareVersions(String v1, String v2) {
  List<int> parts1 = v1
      .split(RegExp(r'\+|\-'))
      .first
      .split('.')
      .map(int.parse)
      .toList();
  List<int> parts2 = v2
      .split(RegExp(r'\+|\-'))
      .first
      .split('.')
      .map(int.parse)
      .toList();

  int maxLength = [
    parts1.length,
    parts2.length,
  ].reduce((a, b) => a > b ? a : b);

  // Pad with zeros to make both lists the same length
  while (parts1.length < maxLength) parts1.add(0);
  while (parts2.length < maxLength) parts2.add(0);

  for (int i = 0; i < maxLength; i++) {
    if (parts1[i] > parts2[i]) return 1;
    if (parts1[i] < parts2[i]) return -1;
  }

  return 0;
}

Future<(String?, String?)> getNewAppVersionAndUrl() async {
  String url =
      "https://api.github.com/repos/anubhav-anand22/ak_nc_release/releases";

  var response = await http.get(
    Uri.parse(url),
    headers: {
      'User-Agent': 'DartApp', // GitHub API requires a user-agent
    },
  );

  if (response.statusCode != 200) return (null, null);

  final body = response.body;

  final data = json.decode(body);
  final firstItem = data[0];

  String? newAppVersion = firstItem["tag_name"] is String
      ? firstItem["tag_name"]
      : null;

  String? apkUrl = firstItem["assets"][0]["browser_download_url"];

  if (apkUrl == null) return (null, null);

  return (newAppVersion, apkUrl);
}

Future<void> showProgressNotification({
  required int progress,
  required int max,
  indeterminate = false,
}) async {
  final androidDetails = AndroidNotificationDetails(
    'Download_new_apk_version',
    'Download new apk version',
    channelDescription: 'Download_new_apk_version',
    channelShowBadge: false,
    importance: Importance.high,
    priority: Priority.high,
    onlyAlertOnce: true,
    showProgress: true,
    maxProgress: max,
    progress: progress,
    indeterminate: indeterminate,
    icon: 'ic_launcher',
    actions: <AndroidNotificationAction>[
      AndroidNotificationAction(
        'cancel_download',
        'Cancel',
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ],
  );

  final notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    2, // ID
    'Downloading new apk ${((progress / max) * 100).toInt()}%',
    '${((progress / max) * 100).toInt()}%',
    notificationDetails,
  );
}
