import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:ak_nc/components/TwoBtnRow.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperFn/removeDashLine.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';
import 'package:ak_nc/utils/helperClass/Debouncer.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<(String, Color, Color)> novelThemes = [
  // Light Themes
  (
    'Light Classic',
    Color(0xFFFFFFFF),
    Color(0xFF000000),
  ), // White bg, black text
  (
    'Light Sepia',
    Color(0xFFFFF8E1),
    Color(0xFF5D4037),
  ), // Soft yellow bg, brown text
  (
    'Light Cool Gray',
    Color(0xFFF0F4F8),
    Color(0xFF2E3A59),
  ), // Light gray bg, dark bluish text
  (
    'Light Cream',
    Color(0xFFFFFDE7),
    Color(0xFF3E2723),
  ), // Cream bg, dark brown text
  (
    'Light Sky',
    Color(0xFFE3F2FD),
    Color(0xFF0D47A1),
  ), // Pale blue bg, navy text
  // Dark Themes
  ('Dark Classic', Color(0xFF121212), Color(0xFFE0E0E0)), // Dark bg, light text
  (
    'Dark Sepia',
    Color(0xFF2E2B25),
    Color(0xFFE1C699),
  ), // Dark brown bg, warm beige text
  (
    'Dark Blue Night',
    Color(0xFF0D1B2A),
    Color(0xFFBFD7ED),
  ), // Navy bg, soft light blue text
  (
    'Dark Olive',
    Color(0xFF1C1F1A),
    Color(0xFFD4E157),
  ), // Deep green bg, yellow-green text
  (
    'Dark Gray',
    Color(0xFF1E1E1E),
    Color(0xFFCCCCCC),
  ), // Gray bg, soft white text
];

class NovelViewerScreen extends StatefulWidget {
  final int index;
  final bool isReversed;
  final List<ChapterObj> chapObjList;

  const NovelViewerScreen({
    super.key,
    required this.index,
    required this.isReversed,
    required this.chapObjList,
  });

  @override
  State<NovelViewerScreen> createState() => _NovelViewerScreenState();
}

class ParaStrAndKeyItem {
  final String para;
  final GlobalKey key;

  ParaStrAndKeyItem(this.para, this.key);
}

class _NovelViewerScreenState extends State<NovelViewerScreen> {
  final Battery _battery = Battery();
  final FlutterTts flutterTts = FlutterTts();
  final debouncer = Debouncer(delay: Duration(milliseconds: 500));
  // final logger = PersistentLogger();
  double fontSize = 16;

  late Timer _timer;
  late StreamSubscription<BatteryState> _batteryStateSubscription;

  // bool isPaused = true;

  final ValueNotifier<int> novelThemeIndex = ValueNotifier(0);
  final ValueNotifier<bool> isPaused = ValueNotifier(true);
  final ValueNotifier<List<ParaStrAndKeyItem>?> novelParaList = ValueNotifier(
    [],
  );
  final ValueNotifier<bool> isFetchingListData = ValueNotifier(true);
  final ValueNotifier<int> selectedIndex = ValueNotifier(0);
  final ValueNotifier<String> headerTitle = ValueNotifier("");
  final ValueNotifier<(int, bool)> batteryStat = ValueNotifier((0, false));
  final ValueNotifier<String> timeStr = ValueNotifier("");
  final ValueNotifier<(double, double)> readProgress = ValueNotifier((
    1.0,
    0.0,
  ));
  int speechListIndex = -1;
  bool shouldPlay = false;

  final ScrollController _scrollController = ScrollController();

  void setTheme({int? index, double? fontSize}) {
    SharedPreferences.getInstance().then((prefs) {
      // double? fSize = prefs.getDouble("NOVEL_PRE_FONT_SIZE");
      // int? thmIndex = prefs.getInt("NOVEL_PRE_THEME_INDEX");

      if (index != null) prefs.setInt("NOVEL_PRE_THEME_INDEX", index);
      if (fontSize != null) prefs.setDouble("NOVEL_PRE_FONT_SIZE", fontSize);
    });
  }

  Future<void> loadParaList(int index) async {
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
      var (
        String? headerT,
        List<String>? novelPara,
      ) = await scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId]!
          .getNovelParas(chapterObj.chapUrl, null);

      if (novelPara == null) {
        novelParaList.value = null;
        return;
      }

      headerTitle.value = headerT ?? "";
      novelParaList.value = novelPara
          .map((e) => ParaStrAndKeyItem(e, GlobalKey()))
          .toList();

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

      await DatabaseProvider.appDatabase.setNCHistory(
        chapterObj.NCId,
        chapterObj.chapId,
        chapProgress.toInt(),
      );
    } catch (e) {
      print(e);
    } finally {
      isFetchingListData.value = false;
    }
  }

  Future<void> moveToA() async {
    if (selectedIndex.value < (widget.chapObjList.length - 1)) {
      selectedIndex.value = selectedIndex.value + 1;
      isFetchingListData.value = true;
      await loadParaList(selectedIndex.value);
      _scrollController.animateTo(
        0.0,
        duration: Duration(microseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> moveToB() async {
    if (selectedIndex.value > 0) {
      selectedIndex.value = selectedIndex.value - 1;
      isFetchingListData.value = true;
      await loadParaList(selectedIndex.value);
      _scrollController.animateTo(
        0.0,
        duration: Duration(microseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void next() async {
    if (widget.isReversed) {
      await moveToB();
    } else {
      await moveToA();
    }
  }

  void previous() async {
    if (widget.isReversed) {
      await moveToA();
    } else {
      await moveToB();
    }
  }

  void speechHandler(int index) {
    setState(() {
      speechListIndex = index;
    });
    void helper(int i) async {
      int iLen = (novelParaList.value?.length ?? 1) - 1;
      if (iLen == 0) return;
      final txt = novelParaList.value?[i].para.trim() ?? "";
      if (txt.isEmpty) {
        helper(min(i + 1, iLen));
        return;
      }
      final context = novelParaList.value?[i].key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: Duration(seconds: 1),
          curve: Curves.easeInOut,
        );
      }
      await flutterTts.speak(removeDashLine(txt));
    }

    helper(speechListIndex);

    flutterTts.setCompletionHandler(() {
      int len = (novelParaList.value?.length ?? 0);

      if (shouldPlay && speechListIndex < (len - 1)) {
        setState(() {
          speechListIndex = speechListIndex + 1;
        });
        helper(speechListIndex);
      } else {
        // shouldPlay = false;
        ChapterObj chapterObj = widget.chapObjList[selectedIndex.value];
        DatabaseProvider.appDatabase.setNCHistory(
          chapterObj.NCId,
          chapterObj.chapId,
          100,
        );
        flutterTts.stop();
        setState(() {
          speechListIndex = -1;
          shouldPlay = false;
          isPaused.value = true;
        });
      }
    });
  }

  void showBottomSheet(String url, int index) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
    double screenWidth = MediaQuery.of(context).size.width;
    int themeColumnNum = 3;
    double themeColumnPadding = 10;
    double themeColumnWidth =
        (screenWidth / themeColumnNum) -
        ((themeColumnNum - 1) * themeColumnPadding);
    final fSize = ValueNotifier(fontSize);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.all(16),
                children: [
                  Text(
                    widget.chapObjList[selectedIndex.value].chapName,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  ValueListenableBuilder(
                    valueListenable: isPaused,
                    builder: (context, isPausedS, _) {
                      return Column(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: appColors.primary,
                            ),
                            onPressed: () async {
                              if (isPausedS) {
                                shouldPlay = true;
                                speechHandler(index);
                              } else {
                                shouldPlay = false;
                                await flutterTts.stop();
                              }
                            },
                            child: SizedBox(
                              width: double.infinity,
                              child: isPausedS
                                  ? Text(
                                      "Start speech from \"${novelParaList.value?[index].para.substring(0, 10) ?? ""}\"",
                                      style: TextStyle(
                                        color: appColors.primaryTxt,
                                      ),
                                    )
                                  : Text(
                                      "Pause speech",
                                      style: TextStyle(
                                        color: appColors.primaryTxt,
                                      ),
                                    ),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: appColors.primary,
                            ),
                            onPressed: () async {
                              if (isPausedS) {
                                shouldPlay = true;
                                speechHandler(0);
                              } else {
                                shouldPlay = false;
                                await flutterTts.stop();
                              }
                            },
                            child: SizedBox(
                              width: double.infinity,
                              child: isPausedS
                                  ? Text(
                                      "Start speech from start",
                                      style: TextStyle(
                                        color: appColors.primaryTxt,
                                      ),
                                    )
                                  : Text(
                                      "Pause speech",
                                      style: TextStyle(
                                        color: appColors.primaryTxt,
                                      ),
                                    ),
                            ),
                          ),
                          speechListIndex == -1
                              ? SizedBox.shrink()
                              : ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: appColors.primary,
                                  ),
                                  onPressed: () async {
                                    if (isPausedS) {
                                      shouldPlay = true;
                                      speechHandler(speechListIndex);
                                    } else {
                                      shouldPlay = false;
                                      await flutterTts.stop();
                                    }
                                  },
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: isPausedS
                                        ? Text(
                                            'Continue from "${novelParaList.value?[speechListIndex].para.substring(0, 10) ?? ""}"',
                                            style: TextStyle(
                                              color: appColors.primaryTxt,
                                            ),
                                          )
                                        : Text(
                                            "Pause speech",
                                            style: TextStyle(
                                              color: appColors.primaryTxt,
                                            ),
                                          ),
                                  ),
                                ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ValueListenableBuilder(
                        valueListenable: fSize,
                        builder: (ctx, fSizeS, _) {
                          return Text("Font size $fSizeS");
                        },
                      ),
                      Row(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: appColors.primary,
                            ),
                            onPressed: () => setState(() {
                              fontSize = min(fontSize + 1, 72);
                              fSize.value = fontSize;
                              setTheme(fontSize: fontSize);
                            }),
                            child: Icon(Icons.add, color: appColors.primaryTxt),
                          ),
                          SizedBox(width: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: appColors.primary,
                            ),
                            onPressed: () => setState(() {
                              fontSize = max(fontSize - 1, 8);
                              fSize.value = fontSize;
                              setTheme(fontSize: fontSize);
                            }),
                            child: Icon(
                              Icons.remove,
                              color: appColors.primaryTxt,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text("Theme"),
                  SizedBox(height: 10),
                  ValueListenableBuilder(
                    valueListenable: novelThemeIndex,
                    builder: (ctx, novelThemeIndexS, _) {
                      return Wrap(
                        spacing: themeColumnPadding,
                        runSpacing: themeColumnPadding,
                        children: [
                          ...List.generate(novelThemes.length, (index) {
                            final (String name, Color bgColor, Color txtColor) =
                                novelThemes[index];
                            return InkWell(
                              onTap: () {
                                novelThemeIndex.value = index;
                              },
                              child: Container(
                                padding: EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    novelThemeIndexS == index
                                        ? (themeColumnWidth / 2)
                                        : 10,
                                  ),
                                  color: bgColor,
                                  border: Border.all(
                                    width: 2,
                                    color: novelThemeIndexS == index
                                        ? appColors.primary
                                        : Color.fromARGB(0, 255, 255, 255),
                                  ),
                                ),
                                width: themeColumnWidth,
                                height: themeColumnWidth,
                                child: Center(
                                  child: Text(
                                    name,
                                    style: TextStyle(color: txtColor),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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
    print(
      "------------------ chap progress set [novel] -------------------------",
    );
    // var (double t, double p) = readProgress.value;
    // if (p > _scrollController.position.pixels) return;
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

  void initTts() async {
    // important!
    await flutterTts.awaitSpeakCompletion(true);
    await Future.delayed(Duration(milliseconds: 300));
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.5);
    print(await flutterTts.setEngine("en-US"));
    flutterTts.setErrorHandler((msg) {
      print("TTS ERROR: $msg");
      isPaused.value = true;
      // isPaused.value = true;
    });
    flutterTts.setStartHandler(() {
      print("Speech started");
      isPaused.value = false;
    });
    flutterTts.setCompletionHandler(() {
      print("Speech completed");
    });
    flutterTts.setCancelHandler(() {
      print("Speech cancelled");
      isPaused.value = true;
    });
    flutterTts.setPauseHandler(() {
      print("Speech paused");
      isPaused.value = true;
    });
    flutterTts.setContinueHandler(() {
      print("Speech continue");
      isPaused.value = false;
    });
  }

  void novelThemeChangeHandler() {
    setTheme(index: novelThemeIndex.value);
  }

  @override
  void initState() {
    super.initState();
    // Enter full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    selectedIndex.value = widget.index;
    headerTitle.value = widget.chapObjList[widget.index].chapName;
    SharedPreferences.getInstance().then((prefs) {
      double? fSize = prefs.getDouble("NOVEL_PRE_FONT_SIZE");
      int? thmIndex = prefs.getInt("NOVEL_PRE_THEME_INDEX");

      setState(() {
        if (fSize != null) fontSize = fSize;
      });
      if (thmIndex != null) novelThemeIndex.value = thmIndex;
    });
    novelThemeIndex.addListener(novelThemeChangeHandler);
    loadParaList(widget.index);
    loadBatteryData();
    setTime();
    _scrollController.addListener(() {
      debouncer.run((value) {
        setReadingProgressVal();
      }, null);
    });
    if (Platform.isAndroid) {
      flutterTts.getDefaultEngine;
      flutterTts.getDefaultVoice;
      // _getDefaultVoice();
    }
    initTts();
  }

  @override
  void dispose() {
    // Exit full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _timer.cancel();
    _batteryStateSubscription.cancel();
    novelThemeIndex.removeListener(novelThemeChangeHandler);
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ChapterObj chapterObj = widget.chapObjList[widget.index];
    // Scrapper? scr =
    //     scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
    // String referer = "${scr?.baseUrl}/" ?? "https://google.com/";
    return ValueListenableBuilder(
      valueListenable: novelThemeIndex,
      builder: (context, novelThemeIndexS, _) {
        final (String name, Color bgColor, Color txtColor) =
            novelThemes[novelThemeIndexS];
        return Scaffold(
          // appBar: AppBar(title: Text(widget.chapObjList[widget.index].chapName)),
          backgroundColor: bgColor,
          body: LayoutBuilder(
            builder: (context, container) {
              return ValueListenableBuilder(
                valueListenable: isFetchingListData,
                builder: (isFetchingListDataCtx, isFetchingListDataValue, _) {
                  if (isFetchingListDataValue) {
                    return SizedBox(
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
                    valueListenable: novelParaList,
                    builder: (context, value, _) {
                      if (value == null) {
                        return Text("Unable to fetch image list");
                      }
                      return Column(
                        children: [
                          Expanded(
                            child: ListView(
                              controller: _scrollController,
                              physics: BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 16,
                              ),
                              children: [
                                // 🔼 Top widget
                                Center(
                                  child: ValueListenableBuilder(
                                    valueListenable: headerTitle,
                                    builder: (context, value, _) {
                                      return Text(
                                        '📖 Chapter: $value',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: txtColor,
                                        ),
                                      );
                                    },
                                  ),
                                ),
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
                                  return GestureDetector(
                                    key: value[index].key,
                                    onTap: () => showBottomSheet(
                                      value[index].para,
                                      index,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Text(
                                        value[index].para,
                                        style: TextStyle(
                                          fontSize: fontSize,
                                          height: 1.5,
                                          color: txtColor,
                                        ),
                                      ),
                                    ),
                                  );
                                }),

                                // // 🔁 Paragraphs as a list
                                // ...value.mapIndexed((index, para) {
                                //   return GestureDetector(
                                //     onTap: () => showBottomSheet(para, index),
                                //     child: Padding(
                                //       padding: const EdgeInsets.only(bottom: 12),
                                //       child: Text(
                                //         para,
                                //         style: TextStyle(fontSize: 16, height: 1.5),
                                //       ),
                                //     ),
                                //   );
                                // }),

                                // 🔽 Bottom widget
                                SizedBox(height: 30),
                                Center(
                                  child: Text(
                                    '--- End of Chapter ---',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                SizedBox(height: 30),
                                // Row(children: [Container(child: Text("Next"))]),
                                ValueListenableBuilder(
                                  valueListenable: selectedIndex,
                                  builder: (ctx, selectedIndex, _) {
                                    return ButtonRow(
                                      button2Text: "Next",
                                      button1Text: "Previous",
                                      onButton1Tap: () {},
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
                                    var (int bLevel, bool isCharging) =
                                        batteryStat;
                                    return Row(
                                      children: [
                                        Icon(
                                          isCharging
                                              ? Icons.battery_charging_full
                                              : Icons.battery_full,
                                          size: 14,
                                          color: txtColor,
                                        ),
                                        Text(
                                          "$bLevel%",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: txtColor,
                                          ),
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
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: txtColor,
                                      ),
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
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: txtColor,
                                      ),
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
                      //     return GestureDetector(
                      //       child: Text(value[index]),
                      //       onTap: () {
                      //         showBottomSheet(value[index], index);
                      //       },
                      //     );
                      //     // return AspectRatioImage(
                      //     //   url: value[index],
                      //     //   referer: referer,
                      //     //   onTap: showBottomSheet,
                      //     // );
                      //   },
                      // );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

// class AspectRatioImage extends StatelessWidget {
//   final String url;
//   final String referer;
//   final Function(String url) onTap;

//   const AspectRatioImage({
//     required this.url,
//     required this.referer,
//     required this.onTap,
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return GestureDetector(
//           onTap: () {
//             onTap(url);
//           },
//           child: CachedNetworkImage(
//             imageUrl: url,
//             httpHeaders: {"Referer": referer},
//             progressIndicatorBuilder: (context, url, downloadProgress) {
//               return Padding(
//                 padding: EdgeInsetsGeometry.symmetric(
//                   vertical: 100,
//                   horizontal: 20,
//                 ),
//                 child: Column(
//                   children: [
//                     CircularProgressIndicator(value: downloadProgress.progress),
//                     Text(
//                       '${((downloadProgress.progress ?? 0) * 100).toStringAsFixed(0)}%',
//                     ),
//                   ],
//                 ),
//               );
//             },
//             errorWidget: (context, url, error) => Icon(Icons.error),
//           ),
//         );
//       },
//     );
//   }
// }
