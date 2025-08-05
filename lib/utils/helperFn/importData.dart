import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/update_screen.dart';
import 'package:ak_nc/utils/helperFn/requestNotificationPermission.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/export_data.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void importData({ValueNotifier<UpdateProgress>? updateNotifier}) async {
  await requestNotificationPermission();
  final receivePort = ReceivePort();
  final completer = Completer<String>();

  receivePort.listen((msg) {
    if (msg is String && msg == "END") {
      completer.complete(msg);
      receivePort.close();
      print("Closing");
    }
  });

  final RootIsolateToken? rootIsolateToken = RootIsolateToken.instance;
  if (rootIsolateToken != null) {
    await Isolate.spawn(
      importDataHelperFn,
      IsolateInitData(receivePort.sendPort, rootIsolateToken, updateNotifier),
    );
  }

  // Listen for messages from the isolate
  await completer.future;
}

class IsolateInitData {
  final SendPort sendPort;
  final RootIsolateToken token;
  final ValueNotifier<UpdateProgress>? updateProgress;

  IsolateInitData(this.sendPort, this.token, this.updateProgress);
}

void importDataHelperFn(IsolateInitData isolateData) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(isolateData.token);
  try {
    var androidDetails = AndroidNotificationDetails(
      'importing_nc_data_json',
      'Importing NC data',
      channelDescription: 'Importing data',
      channelShowBadge: false,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      showProgress: true,
      indeterminate: true,
      icon: 'refresh',
    );

    var notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // ID
      'Importing NC data',
      'Importing NC data',
      notificationDetails,
    );

    final result = await FilePicker.platform.pickFiles(
      // allowedExtensions: ["json"],
      dialogTitle: "Select NC backup json file",
      // type: FileType.custom,
      withReadStream: true,
    );

    final filePath = result?.files.single.path;

    if (result == null || filePath == null) return print("no file path");

    final file = File(filePath);

    final content = await file.readAsString();
    final jsonData = jsonDecode(content);

    // Example: if jsonData is a map
    if (jsonData is Map<String, dynamic>) {
      // Access keys: jsonData['keyName']
      ExportData exportData = ExportData.fromJson(jsonData);

      int total =
          exportData.chapterObjList.length + exportData.ncObjList.length;

      int c = 100;
      int p = (exportData.ncObjList.length / c).ceil();
      for (var i = 0; i < p; i++) {
        int start = c * i;
        int end = c * (i + 1);
        end = end.clamp(start, exportData.ncObjList.length);
        await DatabaseProvider.appDatabase.insertNCList(
          exportData.ncObjList.sublist(start, end),
        );
        await showProgressNotification(end, total);
        // await Future.delayed(Duration(milliseconds: 500));
      }

      p = (exportData.chapterObjList.length / c).ceil();
      for (var i = 0; i < p; i++) {
        int start = c * i;
        int end = c * (i + 1);
        end = end.clamp(start, exportData.chapterObjList.length);
        await DatabaseProvider.appDatabase.insertChapterList(
          exportData.chapterObjList.sublist(start, end),
        );
        await showProgressNotification(end, total);
        // await Future.delayed(Duration(milliseconds: 500));
      }
    } else {
      print("----------------- not a Map");
    }

    androidDetails = AndroidNotificationDetails(
      'importing_nc_data_json',
      'Importing NC data',
      channelDescription: 'Exported data',
      channelShowBadge: false,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      indeterminate: false,
      icon: 'refresh',
    );

    notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // ID
      'Imported NC data',
      'Imported NC data',
      notificationDetails,
    );
  } catch (e) {
    print(e);
    final androidDetails = AndroidNotificationDetails(
      'importing_nc_data_json',
      'Importing NC data',
      channelDescription: 'Imported data',
      channelShowBadge: false,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      icon: 'refresh',
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // ID
      'Import fail ❌',
      'Import fail ❌',
      notificationDetails,
    );
  } finally {
    isolateData.sendPort.send("END");
  }
}

Future<void> showProgressNotification(int progress, int max) async {
  final androidDetails = AndroidNotificationDetails(
    'importing_nc_data_json',
    'Importing NC data',
    channelDescription: 'Imported data',
    channelShowBadge: false,
    importance: Importance.high,
    priority: Priority.high,
    onlyAlertOnce: true,
    showProgress: true,
    maxProgress: max,
    progress: progress,
    indeterminate: false,
    icon: 'refresh',
  );

  final notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    1, // ID
    'Importing NC data $progress/$max',
    '$progress/$max',
    notificationDetails,
  );
}
