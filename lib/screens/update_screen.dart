import 'dart:async';
import 'dart:isolate';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/info_screen.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/isInternetAvailable.dart';
import 'package:ak_nc/utils/helperFn/requestNotificationPermission.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:ak_nc/utils/models/update_nc_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class UpdateProgress {
  final int total;
  final int progress;

  UpdateProgress(this.total, this.progress);
}

class IsolateInitData {
  final SendPort sendPort;
  final RootIsolateToken token;
  final ValueNotifier<UpdateProgress> updateProgress;

  IsolateInitData(this.sendPort, this.token, this.updateProgress);
}

class _UpdateScreenState extends State<UpdateScreen> {
  ValueNotifier<List<UpdateNcObj>> updateObjList = ValueNotifier([]);
  ValueNotifier<UpdateProgress> updateProgress = ValueNotifier(
    UpdateProgress(1, 0),
  );
  bool isLoading = false;
  DateTime? lastTimeUpdated;
  PersistentLogger? logger;

  void setLastTimeUpdated() async {
    try {
      DateTime time = DateTime.now();
      setState(() {
        lastTimeUpdated = time;
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString("LAST_TIME_UPDATED", time.toIso8601String());
    } catch (e) {
      print(e);
      logger?.error("Update screen setLastTimeUpdated $e");
    }
  }

  void setLogger() async {
    try {
      logger = await PersistentLogger.create(debugMode: true);
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateHandler() async {
    try {
      bool isNet = await isInternetAvailable();
      if (!isNet) {
        Fluttertoast.showToast(
          msg: "Internet is not available!",
          textColor: Colors.red,
        );
        return;
      }
    } catch (e) {
      logger?.error("Check internet $e");
      print(e);
    }
    setLastTimeUpdated();
    try {
      if (isLoading) return;
      isLoading = true;
      await requestNotificationPermission();
      final receivePort = ReceivePort();
      final completer = Completer<String>();

      showProgressNotification(progress: 0, max: 1, indeterminate: true);

      receivePort.listen((message) {
        if (message is Map) {
          final msg = message["msg"];

          if (msg == "NEW_CHAPS") {
            final UpdateNcObj? data = message["data"];
            if (data != null) {
              Iterable<UpdateNcObj> filteredList = updateObjList.value.where(
                (e) => e.NCId != data.NCId,
              );
              updateObjList.value = [data, ...filteredList];
            }
          } else if (msg == "END") {
            completer.complete(msg);
            receivePort.close();
          } else if (msg == "LOG") {
          } else if (msg == "PROGRESS") {
            UpdateProgress p = message["data"];
            try {
              showProgressNotification(progress: p.progress, max: p.total);
            } catch (e) {
              print(e);
              logger?.error("Update screen", e);
            }
          }
        } else if (message == "END") {
          completer.complete(message);
          receivePort.close();
        }
      });

      final RootIsolateToken? rootIsolateToken = RootIsolateToken.instance;
      if (rootIsolateToken != null) {
        await Isolate.spawn(
          bgUpdateHandler,
          IsolateInitData(
            receivePort.sendPort,
            rootIsolateToken,
            updateProgress,
          ),
        );
      }

      // Listen for messages from the isolate
      await completer.future;
    } catch (e) {
      print(e);
      logger?.error('Update error $e');
    } finally {
      isLoading = false;
    }
  }

  void loadInitData() async {
    List<UpdateNcObj> list = (await DatabaseProvider.appDatabase
        .getUpdateNCObjList());

    list.sort((a, b) => b.position.compareTo(a.position));
    updateObjList.value = list;

    //Set last updated time;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final timeStr = prefs.getString("LAST_TIME_UPDATED");
    if (timeStr != null) {
      final time = DateTime.parse(timeStr);
      setState(() {
        lastTimeUpdated = time;
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setLogger();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      loadInitData();
    });
  }

  @override
  Widget build(BuildContext context) {
    // final usableHeight =
    //     MediaQuery.of(context).size.height -
    //     MediaQuery.of(context).padding.top -
    //     MediaQuery.of(context).padding.bottom;
    return Scaffold(
      appBar: AppBar(
        title: Text("Update"),
        actions: [
          IconButton(onPressed: updateHandler, icon: Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: updateHandler,
        child: ValueListenableBuilder(
          valueListenable: updateObjList,
          builder: (context, updateObjList, _) {
            if (updateObjList.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: [
                    Text(
                      "૮(˶ㅠ︿ㅠ)ა",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text("No updates yet"),
                    ElevatedButton(
                      onPressed: updateHandler,
                      child: Text("Refresh"),
                    ),
                    //                     Text('''

                    // ''', textAlign: TextAlign.center),
                  ],
                ),
              );
            }
            return ListView(
              padding: EdgeInsets.all(10),
              children: [
                lastTimeUpdated == null
                    ? SizedBox.shrink()
                    : Text(
                        'Last: ${DateFormat("dd-MM-yyyy hh:mm a").format(lastTimeUpdated!)}',
                        style: TextStyle(fontSize: 12),
                      ),
                ...List.generate(updateObjList.length, (index) {
                  UpdateNcObj updateNcObj = updateObjList[index];
                  return ExpansionTile(
                    title: Text(updateNcObj.title),
                    subtitle: Text(
                      '${DateFormat("dd-MM-yyyy hh:mm a").format(updateNcObj.createdAt)} ${updateNcObj.scrapperNCType.toString().split('.').last} ${updateNcObj.scrapperId}',
                    ),
                    leading: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InfoScreen(
                              simpleInitData: Scrapper_basic_obj(
                                name: updateNcObj.title,
                                thumbnail: updateNcObj.thumbnail,
                                link: updateNcObj.NCInfoPageLink,
                                scrapperNCType: updateNcObj.scrapperNCType,
                                scrapperId: updateNcObj.scrapperId,
                              ),
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          8,
                        ), // optional rounded corners
                        child: CachedNetworkImage(
                          httpHeaders: {
                            "Referer":
                                "${scrappers[updateNcObj.scrapperNCType]?[updateNcObj.scrapperId]?.baseUrl}/",
                            "User-Agent":
                                "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                            "Accept":
                                "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                          },
                          imageUrl: updateNcObj.thumbnail,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    children: List.generate(updateNcObj.newChapList.length, (
                      index,
                    ) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InfoScreen(
                                simpleInitData: Scrapper_basic_obj(
                                  name: updateNcObj.title,
                                  thumbnail: updateNcObj.thumbnail,
                                  link: updateNcObj.NCInfoPageLink,
                                  scrapperNCType: updateNcObj.scrapperNCType,
                                  scrapperId: updateNcObj.scrapperId,
                                ),
                                openChapId:
                                    updateNcObj.newChapList[index].chapId,
                              ),
                            ),
                          );
                        },
                        child: ListTile(
                          title: Text(updateNcObj.newChapList[index].chapName),
                        ),
                      );
                    }),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

void bgUpdateHandler(IsolateInitData isolateData) async {
  SendPort sendPort = isolateData.sendPort;
  BackgroundIsolateBinaryMessenger.ensureInitialized(isolateData.token);
  DateTime currentTime = DateTime.now();

  List<NCObj> ncObjList = await DatabaseProvider.appDatabase.getNCList(
    isOnlyFav: true,
  );
  final updateProgress = isolateData.updateProgress;
  updateProgress.value = UpdateProgress(ncObjList.length, 0);

  var lock = Lock();

  int totalNew = 0;

  void log(String message) {
    print(
      '$message]===============================================================',
    );
    // sendPort.send({"msg": "LOG", "data": message});
  }

  Future<void> a(NCObj? ncObj) async {
    int p = updateProgress.value.progress + 1;
    updateProgress.value = UpdateProgress(updateProgress.value.total, p);
    // showProgressNotification(p, updateProgress.value.total);
    sendPort.send({"msg": "PROGRESS", "data": updateProgress.value});
    await Future.delayed(Duration(milliseconds: 500));
    //TODO: remove delayed
    log(
      "[${updateProgress.value.progress}/${updateProgress.value.total}] ${ncObj!.title}",
    );
  }

  // final listLock = Object(); // Mutex via lock object

  Future<void> helper() async {
    while (true) {
      NCObj? ncObj;
      // Safely remove from shared list
      await lock.synchronized(() {
        if (ncObjList.isNotEmpty) {
          ncObj = ncObjList.removeLast();
        }
      });

      log("removing last item ${ncObj?.title}");

      if (ncObj == null) return;

      log("Processing: ${ncObj!.title}");

      ScrapperInfoReturnObj? result;

      // final result = await scrappers[ncObj!.scrapperNCType]?[ncObj!.scrapperId]
      //     ?.getInfoPageData(ncObj!.NCInfoPageLink, true);

      try {
        result = await scrappers[ncObj!.scrapperNCType]?[ncObj!.scrapperId]
            ?.getInfoPageData(ncObj!.NCInfoPageLink, true);
      } on TimeoutException catch (_) {
        print("4444444444444444444 timeout 4444444444444444444");
        await a(ncObj);
        continue;
      } catch (e) {
        await a(ncObj);
        continue;
      }

      log("Scrapped ${ncObj!.title}");

      if (result == null || result.latestChaps.isEmpty) {
        await a(ncObj);
        log("No New chaps found ${ncObj!.title}");
        continue;
      }

      log("New chaps found ${ncObj!.title}");

      List<UpdateChapObj> updateChapList = result.latestChaps
          .map((chap) => UpdateChapObj(chap.chapId, chap.chapName))
          .toList();

      final updateNcObj = await DatabaseProvider.appDatabase.insertUpdateNCObj(
        UpdateNcObj(
          0,
          result.ncObj.NCId,
          result.ncObj.NCInfoPageLink,
          result.ncObj.thumbnail,
          result.ncObj.title,
          result.ncObj.scrapperId,
          result.ncObj.scrapperNCType,
          updateChapList,
          currentTime,
        ),
      );

      totalNew++;

      sendPort.send({"msg": "NEW_CHAPS", "data": updateNcObj});

      await a(ncObj);
    }
  }

  // Spawn multiple helpers
  await Future.wait(
    List.generate(
      3,
      (_) => helper().then((e) {
        print("[[[[[[[[[Returned 😍😍😍😍]]]]]]]]]");
        return e;
      }),
    ),
  );

  // await helper().then((e) {
  //   print("[[[[[[[[[Returned 😍😍😍😍]]]]]]]]]");
  //   return e;
  // });

  // await flutterLocalNotificationsPlugin.cancel(0);

  final completedDetails = AndroidNotificationDetails(
    'progress_channel_id',
    'Progress Notifications',
    channelDescription: 'Shows download progress',
    channelShowBadge: false,
    importance: Importance.high,
    priority: Priority.high,
    onlyAlertOnce: true,
    icon: 'refresh',
  );

  final completedNotification = NotificationDetails(android: completedDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    'Update complete',
    'Updated ($totalNew/${updateProgress.value.total})',
    completedNotification,
  );
  log("✅ Update complete.");
  sendPort.send({"msg": "END"});
}

Future<void> showProgressNotification({
  required int progress,
  required int max,
  bool? indeterminate,
}) async {
  final androidDetails = AndroidNotificationDetails(
    'progress_channel_id',
    'Progress Notifications',
    channelDescription: 'Shows download progress',
    channelShowBadge: false,
    importance: Importance.high,
    priority: Priority.high,
    onlyAlertOnce: true,
    showProgress: true,
    maxProgress: max,
    progress: progress,
    indeterminate: indeterminate ?? false,
    icon: 'refresh',
  );

  final notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0, // ID
    'Updating library $progress/$max',
    '$progress/$max',
    notificationDetails,
  );
}
