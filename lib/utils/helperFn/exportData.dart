import 'dart:async';
import 'dart:convert';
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

void exportData({ValueNotifier<UpdateProgress>? updateNotifier}) async {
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
      exportDataHelperFn,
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

void exportDataHelperFn(IsolateInitData isolateData) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(isolateData.token);
  try {
    var androidDetails = AndroidNotificationDetails(
      'exporting_nc_data_json',
      'Exporting NC data',
      channelDescription: 'Exporting data',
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
      'Exporting NC data',
      'Exporting NC data',
      notificationDetails,
    );

    DateTime dateTime = DateTime.now();
    List<NCObj> ncObjList = await DatabaseProvider.appDatabase.getNCList(isOnlyFav: true);
    List<ChapterObj> chapterObjList = await DatabaseProvider.appDatabase
        .getAllChapterList();

    ExportData exportData = ExportData(
      chapterObjList: chapterObjList,
      ncObjList: ncObjList,
      version: 1,
    );

    String str = jsonEncode(exportData.toJson());
    final bytes = utf8.encode(str);

    final result = await FilePicker.platform.saveFile(
      allowedExtensions: ["json"],
      dialogTitle: "Export data transfer file",
      fileName: "AK_NC_EXPORT_${dateTime.microsecondsSinceEpoch}.json",
      bytes: bytes,
    );

    if (result != null) {
      print("✅ File saved at: $result");
    } else {
      print("❌ User canceled or failed to save file");
    }

    androidDetails = AndroidNotificationDetails(
      'exporting_nc_data_json',
      'Exporting NC data',
      channelDescription: 'Exported data',
      channelShowBadge: false,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      icon: 'refresh',
    );

    notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // ID
      'Exported NC data',
      'Exported NC data',
      notificationDetails,
    );
  } catch (e) {
    print(e);
    final androidDetails = AndroidNotificationDetails(
      'exporting_nc_data_json',
      'Exporting NC data',
      channelDescription: 'Exported data',
      channelShowBadge: false,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      icon: 'refresh',
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      1, // ID
      'Export fail ❌',
      'Export fail ❌',
      notificationDetails,
    );
  } finally {
    isolateData.sendPort.send("END");
  }
}
