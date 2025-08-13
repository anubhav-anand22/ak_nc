import 'dart:async';
import 'dart:io';

import 'package:ak_nc/components/TwoBtnRow.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/copyToPictures.dart';
import 'package:ak_nc/utils/helperFn/downloadAndSaveImageWithProgress.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ak_nc/utils/helperClass/Debouncer.dart';

class MangaViewerScreen extends StatefulWidget {
  final int index;
  final bool isReversed;
  final List<ChapterObj> chapObjList;

  MangaViewerScreen({
    required this.index,
    required this.isReversed,
    required this.chapObjList,
  });

  @override
  State<MangaViewerScreen> createState() => _MangaViewerScreenState();
}

class _MangaViewerScreenState extends State<MangaViewerScreen> {
  final Battery _battery = Battery();
  final debouncer = Debouncer(delay: Duration(milliseconds: 500));
  // final logger = PersistentLogger();

  late Timer _timer;
  late StreamSubscription<BatteryState> _batteryStateSubscription;

  final ValueNotifier<List<String>?> mangaImgList = ValueNotifier([]);
  final ValueNotifier<bool> isFetchingListData = ValueNotifier(true);
  final ValueNotifier<int> selectedIndex = ValueNotifier(0);
  final ValueNotifier<(int, bool)> batteryStat = ValueNotifier((0, false));
  final ValueNotifier<String> timeStr = ValueNotifier("");
  final ValueNotifier<(double, double)> readProgress = ValueNotifier((
    1.0,
    0.0,
  ));

  final ScrollController _scrollController = ScrollController();

  final List<CancelToken> cancelTokens = [];

  Future<void> loadUrlList(int index) async {
    try {
      readProgress.value = (1.0, 0.0);
      isFetchingListData.value = true;
      ChapterObj chapterObj = widget.chapObjList[index];
      double chapProgress =
          (await DatabaseProvider.appDatabase.getChapProgress(
                    chapterObj.chapId,
                  ) ??
                  0)
              .toDouble();
      List<String>? imgList =
          await scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId]!
              .getImageUrls(chapterObj.chapUrl);

      if (imgList == null) {
        mangaImgList.value = null;
        return;
      }

      mangaImgList.value = imgList;

      await DatabaseProvider.appDatabase.setNCHistory(
        chapterObj.NCId,
        chapterObj.chapId,
        null,
      );

      if (chapProgress > 0) {
        readProgress.value = (100, chapProgress.toDouble());

        Future.delayed(Duration(milliseconds: 750)).then((dynamic _) {
          final maxScroll = _scrollController.position.maxScrollExtent;
          print("----------maxScroll-------$maxScroll");
          print("----------chapProgress-------$chapProgress");
          final target = maxScroll * (chapProgress / 100).clamp(0.0, 1.0);
          print("----------target-------$target");
          readProgress.value = (
            _scrollController.position.maxScrollExtent,
            target,
          );
        });
      }
    } catch (e) {
      // logger.error("DB ERROR", e);
      print(e);
    } finally {
      isFetchingListData.value = false;
    }
  }

  void showBottomSheet(String url, String filename) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(16),
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.chapObjList[widget.index].chapName,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ListTile(
                leading: Icon(Icons.share),
                title: Text("Download"),
                onTap: () async {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('⌛ Downloading image "$filename"')),
                  );
                  CancelToken cancelToken = CancelToken();
                  cancelTokens.add(cancelToken);
                  final filePath = await downloadAndSaveImageWithProgress(
                    imageUrl: url,
                    filename: filename,
                    onProgress: (r, t) {},
                    cancelToken: cancelToken,
                  );
                  await copyToPictures(filePath, filename);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('✅ Downloaded image "$filename"')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> moveToA() async {
    if (selectedIndex.value < (widget.chapObjList.length - 1)) {
      selectedIndex.value = selectedIndex.value + 1;
      isFetchingListData.value = true;
      await loadUrlList(selectedIndex.value);
      _scrollController.animateTo(
        0.0,
        duration: Duration(microseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> moveToB() async {
    if (selectedIndex.value > 1) {
      selectedIndex.value = selectedIndex.value - 1;
      isFetchingListData.value = true;
      await loadUrlList(selectedIndex.value);
      _scrollController.animateTo(
        0.0,
        duration: Duration(microseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> next() async {
    if (widget.isReversed) {
      await moveToB();
    } else {
      await moveToA();
    }
  }

  Future<void> previous() async {
    if (widget.isReversed) {
      await moveToA();
    } else {
      await moveToB();
    }
  }

  void loadBatteryData() async {
    batteryStat.value = (
      await _battery.batteryLevel,
      await _battery.batteryState == BatteryState.charging,
    );
    _batteryStateSubscription = _battery.onBatteryStateChanged.listen((
      BatteryState batteryState,
    ) async {
      batteryStat.value = (
        await _battery.batteryLevel,
        batteryState == BatteryState.charging,
      );
    });
  }

  void setTime() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      timeStr.value = DateFormat('hh:mm a').format(now);
    });

    final now = DateTime.now();
    timeStr.value = DateFormat('hh:mm a').format(now);
  }

  void setReadingProgressVal() {
    readProgress.value = (
      _scrollController.position.maxScrollExtent,
      _scrollController.position.pixels,
    );
    double progress =
        ((_scrollController.position.pixels /
            _scrollController.position.maxScrollExtent) *
        100);
    ChapterObj chapterObj = widget.chapObjList[selectedIndex.value];
    DatabaseProvider.appDatabase.setNCHistory(
      chapterObj.NCId,
      chapterObj.chapId,
      progress.toInt(),
    );
  }

  @override
  void initState() {
    super.initState();
    // Enter full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    loadUrlList(widget.index);
    selectedIndex.value = widget.index;
    loadBatteryData();
    setTime();
    _scrollController.addListener(() {
      debouncer.run((value) {
        setReadingProgressVal();
      }, null);
    });
  }

  @override
  void dispose() {
    // Exit full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _timer.cancel();
    _batteryStateSubscription.cancel();
    for (var cancelToken in cancelTokens) {
      cancelToken.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ChapterObj chapterObj = widget.chapObjList[widget.index];
    Scrapper? scr =
        scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
    String referer = scr?.baseUrl != null
        ? "${scr?.baseUrl}/"
        : "https://google.com/";
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      // appBar: AppBar(title: Text(widget.chapObjList[widget.index].chapName)),
      body: LayoutBuilder(
        builder: (context, container) {
          return ValueListenableBuilder(
            valueListenable: isFetchingListData,
            builder: (isFetchingListDataCtx, isFetchingListDataValue, _) {
              if (isFetchingListDataValue) {
                return Container(
                  width: container.maxWidth,
                  height: container.maxWidth,
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(20),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        Text('Loading image list'),
                      ],
                    ),
                  ),
                );
              }
              return ValueListenableBuilder(
                valueListenable: mangaImgList,
                builder: (context, value, _) {
                  if (value == null) {
                    return Text("Unable to fetch image list");
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: ListView(
                          controller: _scrollController,
                          children: [
                            SizedBox(height: 20),
                            ValueListenableBuilder(
                              valueListenable: selectedIndex,
                              builder: (ctx, selectedIndex, _) {
                                return ButtonRow(
                                  button2Text: "Next",
                                  button1Text: "Previous",
                                  onButton1Tap: previous,
                                  onButton2Tap: next,
                                  isBtn1Show: selectedIndex > 0,
                                  isBtn2Show:
                                      selectedIndex <
                                      widget.chapObjList.length - 1,
                                );
                              },
                            ),
                            SizedBox(height: 20),
                            ...List.generate(value.length, (index) {
                              return AspectRatioImage(
                                url: value[index],
                                referer: referer,
                                onTap: showBottomSheet,
                                screenWidth: screenWidth,
                                cancelTokenCb: (token) {
                                  cancelTokens.add(token);
                                },
                              );
                            }),
                            ValueListenableBuilder(
                              valueListenable: selectedIndex,
                              builder: (ctx, selectedIndex, _) {
                                return ButtonRow(
                                  button2Text: "Next",
                                  button1Text: "Previous",
                                  onButton1Tap: previous,
                                  onButton2Tap: next,
                                  isBtn1Show: selectedIndex > 0,
                                  isBtn2Show:
                                      selectedIndex <
                                      widget.chapObjList.length - 1,
                                );
                              },
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                      Container(
                        // color: Colors.blue,
                        padding: EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 16,
                        ),
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ValueListenableBuilder(
                              valueListenable: batteryStat,
                              builder: (ctx, batteryStat, _) {
                                var (int bLevel, bool isCharging) = batteryStat;
                                return Row(
                                  children: [
                                    Icon(
                                      isCharging
                                          ? Icons.battery_charging_full
                                          : Icons.battery_full,
                                      size: 14,
                                    ),
                                    Text(
                                      "$bLevel%",
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                );
                              },
                            ),
                            ValueListenableBuilder(
                              valueListenable: readProgress,
                              builder: (ctx, readProgress, _) {
                                var (double total, double progress) =
                                    readProgress;
                                String val = "0%";
                                if (progress > 0) {
                                  val =
                                      '${((progress / total) * 100).toStringAsFixed(1)}%';
                                }
                                return Text(
                                  val,
                                  style: TextStyle(fontSize: 12),
                                );
                                // return Text(
                                //   `${progress / total}`,
                                //   style: TextStyle(fontSize: 12),
                                // );
                              },
                            ),
                            ValueListenableBuilder(
                              valueListenable: timeStr,
                              builder: (ctx, timeStr, _) {
                                return Text(
                                  timeStr,
                                  style: TextStyle(fontSize: 12),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                  // return ListView.builder(
                  //   shrinkWrap: true,
                  //   physics: BouncingScrollPhysics(),
                  //   itemCount: value.length,
                  //   itemBuilder: (context, index) {
                  //     return AspectRatioImage(
                  //       url: value[index],
                  //       referer: referer,
                  //       onTap: showBottomSheet,
                  //     );
                  //   },
                  // );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class AspectRatioImage extends StatelessWidget {
  final String url;
  final String referer;
  final Function(String url, String fileName) onTap;
  final double screenWidth;
  final Function(CancelToken token) cancelTokenCb;

  const AspectRatioImage({
    required this.url,
    required this.referer,
    required this.onTap,
    required this.screenWidth,
    required this.cancelTokenCb,
    super.key,
  });

  Future<String> _loadImg(Function(double) onProgress) async {
    final filename = url.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '');

    CancelToken cancelToken = CancelToken();
    cancelTokenCb(cancelToken);
    return await downloadAndSaveImageWithProgress(
      imageUrl: url,
      filename: filename,
      onProgress: (r, t) {
        onProgress(r / t);
      },
      cancelToken: cancelToken,
    );

    // return DownloadQueue.enqueue<String>(() async {
    //   CancelToken cancelToken = CancelToken();
    //   cancelTokenCb(cancelToken);
    //   return await downloadAndSaveImageWithProgress(
    //     imageUrl: url,
    //     filename: filename,
    //     onProgress: (r, t) {
    //       print(r / t);
    //       onProgress(r / t);
    //     },
    //     cancelToken: cancelToken,
    //   );
    // });

    // return
  }

  @override
  Widget build(BuildContext context) {
    final progressNotifier = ValueNotifier<double>(0);

    return GestureDetector(
      onTap: () => onTap(url, url.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '')),
      child: FutureBuilder<String>(
        future: _loadImg((p) => progressNotifier.value = p),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 100,
                horizontal: 20,
              ),
              child: ValueListenableBuilder<double>(
                valueListenable: progressNotifier,
                builder: (context, progress, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(value: progress),
                      const SizedBox(height: 8),
                      Text('${(progress * 100).toStringAsFixed(1)}%'),
                    ],
                  );
                },
              ),
            );
          } else if (snapshot.hasError) {
            return const Icon(Icons.error, size: 48, color: Colors.red);
          } else {
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: 20),
              child: Image.file(File(snapshot.data!), fit: BoxFit.cover),
            );
          }
        },
      ),
    );
  }
}

class DownloadQueue {
  static final _queue = <Future>[];
  static const maxConcurrent = 3;

  static Future<T> enqueue<T>(Future<T> Function() task) async {
    while (_queue.length >= maxConcurrent) {
      await Future.any(_queue);
    }
    final future = task();
    _queue.add(future);
    future.whenComplete(() => _queue.remove(future));
    return future;
  }
}

// class AspectRatioImage extends StatefulWidget {
//   final String url;
//   final String referer;
//   final Function(String url) onTap;
//   final double screenWidth;

//   const AspectRatioImage({
//     required this.url,
//     required this.referer,
//     required this.onTap,
//     required this.screenWidth,
//     super.key,
//   });

//   @override
//   State<AspectRatioImage> createState() => _AspectRatioImageState();
// }

// class _AspectRatioImageState extends State<AspectRatioImage> {
//   double progress = 0;
//   String? imageFilePath;

//   void loadImg() async {
//     final filename = widget.url.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
//     final filePath = await downloadAndSaveImageWithProgress(
//       imageUrl: widget.url,
//       filename: filename,
//       onProgress: (r, t) {
//         setState(() {
//           progress = (r / t);
//         });
//       },
//     );
//     setState(() {
//       imageFilePath = filePath;
//     });
//   }

//   @override
//   void initState() {
//     loadImg();
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return GestureDetector(
//           onTap: () {
//             widget.onTap(widget.url);
//           },
//           child: imageFilePath == null
//               ? Padding(
//                   padding: const EdgeInsetsGeometry.symmetric(
//                     vertical: 100,
//                     horizontal: 20,
//                   ),
//                   child: Column(
//                     children: [
//                       CircularProgressIndicator(value: progress),
//                       Text('${((progress) * 100).toStringAsFixed(1)}%'),
//                     ],
//                   ),
//                 )
//               : Image.file(File(imageFilePath!)),
//         );
//       },
//     );
//   }
// }
