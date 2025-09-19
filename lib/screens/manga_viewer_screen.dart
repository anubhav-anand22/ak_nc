import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperFn/copyToPictures.dart';
import 'package:ak_nc/utils/helperFn/downloadAndSaveImageWithProgress.dart';
import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
import 'package:ak_nc/utils/helperFn/normalizedFlutterColorToCssRGB.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MangaViewerScreen extends StatefulWidget {
  final int index;
  final bool isReversed;
  final List<ChapterObj> chapObjList;

  const MangaViewerScreen({
    required this.index,
    required this.isReversed,
    required this.chapObjList,
    super.key,
  });

  @override
  State<MangaViewerScreen> createState() => _MangaViewerScreenState();
}

class _MangaViewerScreenState extends State<MangaViewerScreen> {
  final Battery _battery = Battery();
  final timeStr = ValueNotifier<String>("");
  final batteryStat = ValueNotifier<(int, bool)>((0, false));
  final readProgress = ValueNotifier<double>(0);
  final List<CancelToken> cancelTokenArr = [];
  ValueNotifier<List<String?>> imgUrlList = ValueNotifier([]);

  bool isLoading = true;

  late Timer _timer;
  StreamSubscription<BatteryState>? _batteryStateSubscription;
  late WebViewController _webController;

  final DateFormat _timeFmt = DateFormat('hh:mm a');
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.index;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initBattery();
    _initTime();
    _initWebView();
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
                  Fluttertoast.showToast(
                    msg: '⌛ Downloading image "$filename"',
                  );
                  CancelToken cancelToken = CancelToken();
                  cancelTokenArr.add(cancelToken);
                  final filePath = await downloadAndSaveImageWithProgress(
                    imageUrl: url,
                    onProgress: (r, t) {},
                    cancelToken: cancelToken,
                  );
                  await copyToPictures(filePath, filename);
                  Fluttertoast.showToast(msg: '✅ Downloaded image "$filename"');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _initWebView() {
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            // restore progress
            final chapterObj = widget.chapObjList[currentIndex];
            final prog =
                await DatabaseProvider.appDatabase.getChapProgress(
                  chapterObj.chapId,
                ) ??
                0;
            if (prog > 0) {
              _webController.runJavaScript("""
                window.scrollTo(0, document.body.scrollHeight * ${prog / 100});
              """);
            }
          },
        ),
      )
      ..addJavaScriptChannel(
        "Progress",
        onMessageReceived: (msg) {
          final prog = double.tryParse(msg.message) ?? 0.0;
          readProgress.value = prog;
          final chapterObj = widget.chapObjList[currentIndex];
          DatabaseProvider.appDatabase.setNCHistory(
            chapterObj.NCId,
            chapterObj.chapId,
            prog.toInt(),
          );
        },
      )
      ..addJavaScriptChannel(
        "Click",
        onMessageReceived: (msg) {
          final type = msg.message;

          print("type ============== $type");
          if (type == "PRE_BTN_CLICK") {
            _prevChapter();
          } else if (type == "NEXT_BTN_CLICK") {
            _nextChapter();
          }
        },
      )
      ..addJavaScriptChannel(
        "RequestImgLoad",
        onMessageReceived: (msg) async {
          final url = msg.message;
          final cancelToken = CancelToken();
          cancelTokenArr.add(cancelToken);
          final chapterObj = widget.chapObjList[currentIndex];
          final lUrl = await downloadAndSaveImageWithProgress(
            imageUrl: url,
            onProgress: (r, t) {},
            cancelToken: cancelToken,
            referer:
                "${scrappers[chapterObj.scrapperNCType]?[chapterObj.scrapperId]?.baseUrl}/",
          );
          print("lUrl =====> $lUrl");
          final file = File(lUrl);
          final bytes = await file.readAsBytes();
          final base64Str = base64Encode(bytes);
          final imgSrc = 'data:image/jpeg;base64,$base64Str';
          _webController.runJavaScript('''
            var imgCont = document.getElementById("img_zoom_cont");
            var imgEl = document.createElement("img");
            imgEl.src = "$imgSrc";
            imgEl.addEventListener("click", () => {
              ImageClick.postMessage("$url");
            })
            var loaderContEl = document.getElementById("${getFilteredFileName(url)}");
            imgCont.replaceChild(imgEl, loaderContEl);
          ''');
        },
      )
      ..addJavaScriptChannel(
        "ImageClick",
        onMessageReceived: (msg) {
          final url = msg.message;
          if (imgUrlList.value.contains(url)) {
            showBottomSheet(url, getFilteredFileName(url));
            print("url ========> $url");
          }
          // print("index ================================> ${msg.message}");
          // final index = int.parse(msg.message);
          // if (index >= 0) {
          //   final url = imgUrlList.value[index];
          //   if (url != null) {
          //     showBottomSheet(url, getFilteredFileName(url));
          //   }
          // }
        },
      );
    _loadChapter(currentIndex);
  }

  Future<void> _loadChapter(int index) async {
    setState(() {
      isLoading = true;
    });
    final chapterObj = widget.chapObjList[index];
    final scr = scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
    final imgList = await scr!.getImageUrls(chapterObj.chapUrl);
    if (!mounted) return;
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    if (imgList == null || imgList.isEmpty) {
      _webController.loadHtmlString(
        "<h2 style='color:white;text-align:center;'>Unable to load images</h2>",
      );
      return;
    }

    imgUrlList.value = imgList;

    final primaryColorRGB = normalizedFlutterColorToCssRGB(appColors.primary);
    final primaryTxtColorRGB = normalizedFlutterColorToCssRGB(
      appColors.primaryTxt,
    );

    final html =
        """
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, minimum-scale=0.4, maximum-scale=5.0, user-scalable=yes">
        <style>
          body { margin:0; padding:30px 0; background:black; color:white; text-align:center; }
          img { width:100%; display: block;}
          #img_cont {
            display: flex;
            flex-direction: column;
            align-items: center;
            overflow-y: scroll; 
            overflow-x: hidden; 
            overflow-anchor: none;
          }
          #img_zoom_cont {
            display: flex;
            flex-direction: column;
            overflow-y: visible;
            overflow-x: hidden;
            max-height: unset; 
            overflow-anchor: none;
          }
          #img_zoom_cont img {
            overflow-anchor: auto;
          }
          .btn-cont {
            width: 100dvw;
            display: flex;
            gap: 10px;
            padding: 10px 0;
          }
          .btn-cont button {
            flex: 1;
            padding: 10px;
            border-radius: 30px;
            border: none;
            font-size: 16px;
            font-weight: 500;
            background-color: $primaryColorRGB;
            color:  $primaryTxtColorRGB;
          }
          .img-loader-cont {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100px;
          }
          .img-loader {
            width: 40px;
            height: 40px;
            border: 4px $primaryColorRGB solid;
            border-radius: 50%;
            border-bottom-color: rgba(0, 0, 0, 0);
            animation: spin 1s linear infinite;
          }
          @keyframes spin {
            to {
              transform: rotate(360deg);
            }
          }
        </style>
      </head>
      <body>
        <div class="btn-cont">
          <button class="pre-btn">Previous</button>
          <button class="next-btn">Next</button>
        </div>
        <div id="img_cont">
          <div id="img_zoom_cont">
            ${imgList.map((url) => '''<div id="${getFilteredFileName(url)}" class="img-loader-cont"><div class="img-loader"></div></div>''').join("\n")}
          </div>
        </div>
        <div class="btn-cont">
          <button class="pre-btn">Previous</button>
          <button class="next-btn">Next</button>
        </div>
        <script>
          window.addEventListener("scroll", function() {
            const progress = (window.scrollY / (document.body.scrollHeight - window.innerHeight)) * 100;
            Progress.postMessage(progress.toString());
          });
          document.querySelectorAll(".pre-btn").forEach((e) => {
            e.addEventListener("click", () => {
              Click.postMessage("PRE_BTN_CLICK");
            });
          });
          document.querySelectorAll(".next-btn").forEach((e) => {
            e.addEventListener("click", () => {
              Click.postMessage("NEXT_BTN_CLICK");
            });
          });
          
          const urlsJson = "${jsonEncode(imgList).replaceAll(r'\', r'\\').replaceAll('"', r'\"')}";
          const urls = JSON.parse(urlsJson);

          const wait = (t = 500) => new Promise(r => setTimeout(r, t))
          const loadImgs = async () => {
            for(let url of urls) {
              RequestImgLoad.postMessage(url);
              await wait(1000);
            }
          }
          loadImgs();

          const div = document.getElementById("img_cont");
          const zdiv = document.getElementById("img_zoom_cont");
          let initialDistance = null;
          let currentScale = 1;

          function getDistance(touches) {
            const [touch1, touch2] = touches;
            const dx = touch2.clientX - touch1.clientX;
            const dy = touch2.clientY - touch1.clientY;
            return Math.hypot(dx, dy);
          }

          div.addEventListener(
            "touchstart",
            (e) => {
              if (e.touches.length === 2) {
                e.preventDefault();
                initialDistance = getDistance(e.touches);
              }
            },
            { passive: false }
          );

          div.addEventListener(
            "touchmove",
            (e) => {
              if (e.touches.length === 2 && initialDistance !== null) {
                e.preventDefault();
                const currentDistance = getDistance(e.touches);
                const scaleChange = currentDistance / initialDistance;
                const newScale = Math.max(
                  0.2,
                  Math.min(3, currentScale * scaleChange)
                );
                // div.style.zoom = newScale + "%";
                // zdiv.style.transform = `scale(\${newScale})`;
                zdiv.style.width = (window.innerWidth * newScale) + "px";
                console.log(newScale);
                // div.style.height = (window.innerHeight * 2) + "px";
              }
            },
            { passive: false }
          );

          div.addEventListener("touchend", (e) => {
          
            if (e.touches.length < 2) {
              const a =
                parseFloat(
                  zdiv.style.width.replace("px", "")
                ) || window.innerWidth;
              currentScale = a / window.innerWidth
              initialDistance = null;
            }
          });

          
        </script>
      </body>
      </html>
    """;

    print(html);

    //downloadAndSaveImageWithProgress
    // ${imgList.map((url) => "<img src='$url'>").join("\n")}

    setState(() {
      isLoading = false;
    });

    // ${imgList.map((url) => "<img src='$url'>").join("\n")}

    _webController.clearCache();
    _webController.loadHtmlString(html);
  }

  void _initBattery() async {
    batteryStat.value = (
      await _battery.batteryLevel,
      await _battery.batteryState == BatteryState.charging,
    );
    _batteryStateSubscription = _battery.onBatteryStateChanged.listen((
      state,
    ) async {
      batteryStat.value = (
        await _battery.batteryLevel,
        state == BatteryState.charging,
      );
    });
  }

  void _initTime() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      timeStr.value = _timeFmt.format(DateTime.now());
    });
    timeStr.value = _timeFmt.format(DateTime.now());
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _timer.cancel();
    _batteryStateSubscription?.cancel();
    for (var e in cancelTokenArr) {
      e.cancel();
    }
    super.dispose();
  }

  Future<void> _nextChapter() async {
    setState(() {
      isLoading = true;
    });
    if (widget.isReversed) {
      if (currentIndex > 0) {
        setState(() => currentIndex--);
        await _loadChapter(currentIndex);
      }
    } else {
      if (currentIndex < widget.chapObjList.length - 1) {
        setState(() => currentIndex++);
        await _loadChapter(currentIndex);
      }
    }
  }

  Future<void> _prevChapter() async {
    setState(() {
      isLoading = true;
    });
    if (widget.isReversed) {
      if (currentIndex < widget.chapObjList.length - 1) {
        setState(() => currentIndex++);
        await _loadChapter(currentIndex);
      }
    } else {
      if (currentIndex > 0) {
        setState(() => currentIndex--);
        await _loadChapter(currentIndex);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(child: WebViewWidget(controller: _webController)),
              // _navButtons(),
              _footerBar(),
            ],
          ),

          if (isLoading)
            Stack(
              children: [
                // Prevents interaction
                ModalBarrier(
                  dismissible: false,
                  color: Colors.black.withOpacity(0.5),
                ),
                // Spinner
                Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _footerBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder(
            valueListenable: batteryStat,
            builder: (_, stat, __) {
              final (level, charging) = stat;
              return Row(
                children: [
                  Icon(
                    charging ? Icons.battery_charging_full : Icons.battery_full,
                    size: 14,
                  ),
                  Text("$level%", style: const TextStyle(fontSize: 12)),
                ],
              );
            },
          ),
          ValueListenableBuilder(
            valueListenable: readProgress,
            builder: (_, prog, __) => Text(
              "${prog.toStringAsFixed(1)}%",
              style: const TextStyle(fontSize: 12),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: timeStr,
            builder: (_, t, __) =>
                Text(t, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}


// // 🔑 Optimized & Improved MangaViewerScreen
// // Added: Whole list zoom (instead of per-image zoom)
// // Reduced memory usage + cleaned redundant calls

// import 'dart:async';
// import 'dart:io';
// import 'package:ak_nc/components/TwoBtnRow.dart';
// import 'package:ak_nc/db/db.dart';
// import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
// import 'package:ak_nc/utils/helperFn/copyToPictures.dart';
// import 'package:ak_nc/utils/helperFn/downloadAndSaveImageWithProgress.dart';
// import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
// import 'package:ak_nc/utils/models/chapter_obj.dart';
// import 'package:ak_nc/utils/scrappers/main.dart';
// import 'package:battery_plus/battery_plus.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:ak_nc/utils/helperClass/Debouncer.dart';

// class MangaViewerScreen extends StatefulWidget {
//   final int index;
//   final bool isReversed;
//   final List<ChapterObj> chapObjList;

//   const MangaViewerScreen({
//     required this.index,
//     required this.isReversed,
//     required this.chapObjList,
//     super.key,
//   });

//   @override
//   State<MangaViewerScreen> createState() => _MangaViewerScreenState();
// }

// class _MangaViewerScreenState extends State<MangaViewerScreen> {
//   final Battery _battery = Battery();
//   final debouncer = Debouncer(delay: const Duration(milliseconds: 500));
//   final DateFormat _timeFmt = DateFormat('hh:mm a');

//   late Timer _timer;
//   StreamSubscription<BatteryState>? _batteryStateSubscription;

//   final mangaImgList = ValueNotifier<List<String>?>([]);
//   final isFetchingListData = ValueNotifier(true);
//   final selectedIndex = ValueNotifier<int>(0);
//   final batteryStat = ValueNotifier<(int, bool)>((0, false));
//   final timeStr = ValueNotifier<String>("");
//   final readProgress = ValueNotifier<(double, double)>((1.0, 0.0));

//   final ScrollController _scrollController = ScrollController();
//   final List<CancelToken> cancelTokens = [];

//   Future<void> loadUrlList(int index) async {
//     try {
//       readProgress.value = (1.0, 0.0);
//       isFetchingListData.value = true;

//       final chapterObj = widget.chapObjList[index];
//       final chapProgress = (await DatabaseProvider.appDatabase
//                   .getChapProgress(chapterObj.chapId)) ??
//               0;

//       final imgList = await scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId]!
//           .getImageUrls(chapterObj.chapUrl);

//       mangaImgList.value = imgList;
//       await DatabaseProvider.appDatabase.setNCHistory(
//         chapterObj.NCId, chapterObj.chapId, null,
//       );

//       if (chapProgress > 0) {
//         Future.delayed(const Duration(milliseconds: 750), () {
//           final maxScroll = _scrollController.position.maxScrollExtent;
//           final target = maxScroll * (chapProgress / 100).clamp(0.0, 1.0);
//           readProgress.value = (maxScroll, target);
//           _scrollController.jumpTo(target);
//         });
//       }
//     } catch (e) {
//       mangaImgList.value = null;
//     } finally {
//       isFetchingListData.value = false;
//     }
//   }

//   Future<void> changeChapter(int delta) async {
//     final newIndex = selectedIndex.value + delta;
//     if (newIndex >= 0 && newIndex < widget.chapObjList.length) {
//       selectedIndex.value = newIndex;
//       await loadUrlList(newIndex);
//       _scrollController.animateTo(0,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeInOut);
//     }
//   }

//   void loadBatteryData() async {
//     batteryStat.value = (
//       await _battery.batteryLevel,
//       await _battery.batteryState == BatteryState.charging,
//     );
//     _batteryStateSubscription = _battery.onBatteryStateChanged.listen((state) async {
//       batteryStat.value = (
//         await _battery.batteryLevel,
//         state == BatteryState.charging,
//       );
//     });
//   }

//   void setTime() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       timeStr.value = _timeFmt.format(DateTime.now());
//     });
//     timeStr.value = _timeFmt.format(DateTime.now());
//   }

//   void setReadingProgressVal() {
//     final pos = _scrollController.position;
//     readProgress.value = (pos.maxScrollExtent, pos.pixels);
//     final progress = (pos.pixels / (pos.maxScrollExtent == 0 ? 1 : pos.maxScrollExtent)) * 100;
//     final chapterObj = widget.chapObjList[selectedIndex.value];
//     DatabaseProvider.appDatabase.setNCHistory(chapterObj.NCId, chapterObj.chapId, progress.toInt());
//   }

//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     selectedIndex.value = widget.index;
//     loadUrlList(widget.index);
//     loadBatteryData();
//     setTime();

//     _scrollController.addListener(() {
//       debouncer.run((_) => setReadingProgressVal(), null);
//     });
//   }

//   @override
//   void dispose() {
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     _timer.cancel();
//     _batteryStateSubscription?.cancel();
//     for (var token in cancelTokens) {
//       token.cancel();
//     }
//     super.dispose();
//   }

//   // @override
//   // Widget build(BuildContext context) {
//   //   final chapterObj = widget.chapObjList[selectedIndex.value];
//   //   final scr = scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
//   //   final referer = scr?.baseUrl != null ? "${scr!.baseUrl}/" : "https://google.com/";

//   //   return Scaffold(
//   //     body: ValueListenableBuilder(
//   //       valueListenable: isFetchingListData,
//   //       builder: (_, fetching, __) {
//   //         if (fetching) {
//   //           return const Center(
//   //             child: Column(
//   //               mainAxisSize: MainAxisSize.min,
//   //               children: [
//   //                 CircularProgressIndicator(),
//   //                 SizedBox(height: 12),
//   //                 Text("Loading image list"),
//   //               ],
//   //             ),
//   //           );
//   //         }
//   //         return ValueListenableBuilder<List<String>?>(
//   //           valueListenable: mangaImgList,
//   //           builder: (_, value, __) {
//   //             if (value == null) return const Center(child: Text("Unable to fetch images"));
//   //             return Column(
//   //               children: [
//   //                 Expanded(
//   //                   child: InteractiveViewer(
//   //                     panEnabled: true,
//   //                     minScale: 0.5,
//   //                     maxScale: 4.0,
//   //                     child: ListView(
//   //                       controller: _scrollController,
//   //                       children: [
//   //                         const SizedBox(height: 20),
//   //                         _navButtons(),
//   //                         const SizedBox(height: 20),
//   //                         ...value.map((url) => AspectRatioImage(
//   //                               url: url,
//   //                               referer: referer,
//   //                               screenWidth: MediaQuery.of(context).size.width,
//   //                               cancelTokenCb: cancelTokens.add,
//   //                               onTap: (url, name) => _showBottomSheet(url, name),
//   //                             )),
//   //                         _navButtons(),
//   //                         const SizedBox(height: 20),
//   //                       ],
//   //                     ),
//   //                   ),
//   //                 ),
//   //                 _footerBar(),
//   //               ],
//   //             );
//   //           },
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }

//   @override
// Widget build(BuildContext context) {
//   final chapterObj = widget.chapObjList[selectedIndex.value];
//   final scr = scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
//   final referer = scr?.baseUrl != null ? "${scr!.baseUrl}/" : "https://google.com/";

//   return Scaffold(
//     body: ValueListenableBuilder<bool>(
//       valueListenable: isFetchingListData,
//       builder: (_, fetching, __) {
//         if (fetching) {
//           return const Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 12),
//                 Text("Loading image list"),
//               ],
//             ),
//           );
//         }

//         return ValueListenableBuilder<List<String>?>(
//           valueListenable: mangaImgList,
//           builder: (_, value, __) {
//             if (value == null) {
//               return const Center(child: Text("Unable to fetch images"));
//             }

//             return Column(
//               children: [
//                 Expanded(
//                   child: ListView.builder(
//                     controller: _scrollController,
//                     cacheExtent: 2 * MediaQuery.of(context).size.height, // preload
//                     itemCount: value.length + 2, // top + bottom nav
//                     itemBuilder: (context, index) {
//                       if (index == 0) return _navButtons(); // top nav
//                       if (index == value.length + 1) return _navButtons(); // bottom nav

//                       final imgUrl = value[index - 1];
//                       return InteractiveViewer(
//                         panEnabled: true,
//                         minScale: 0.5,
//                         maxScale: 4.0,
//                         child: AspectRatioImage(
//                           url: imgUrl,
//                           referer: referer,
//                           screenWidth: MediaQuery.of(context).size.width,
//                           cancelTokenCb: cancelTokens.add,
//                           onTap: (url, name) => _showBottomSheet(url, name),
//                         ),
//                       );
//                     },
//                   ),
//                 ),

//                 // footer bar
//                 _footerBar(),
//               ],
//             );
//           },
//         );
//       },
//     ),
//   );
// }


//   Widget _navButtons() {
//     return ValueListenableBuilder<int>(
//       valueListenable: selectedIndex,
//       builder: (_, idx, __) {
//         return ButtonRow(
//           button1Text: "Previous",
//           button2Text: "Next",
//           onButton1Tap: () => changeChapter(widget.isReversed ? 1 : -1),
//           onButton2Tap: () => changeChapter(widget.isReversed ? -1 : 1),
//           isBtn1Show: idx > 0,
//           isBtn2Show: idx < widget.chapObjList.length - 1,
//         );
//       },
//     );
//   }

//   Widget _footerBar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
//       width: double.infinity,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           ValueListenableBuilder(
//             valueListenable: batteryStat,
//             builder: (_, stat, __) {
//               final (level, charging) = stat;
//               return Row(
//                 children: [
//                   Icon(charging ? Icons.battery_charging_full : Icons.battery_full, size: 14),
//                   Text("$level%", style: const TextStyle(fontSize: 12)),
//                 ],
//               );
//             },
//           ),
//           ValueListenableBuilder(
//             valueListenable: readProgress,
//             builder: (_, rp, __) {
//               final (total, prog) = rp;
//               final val = prog > 0 ? "${((prog / total) * 100).toStringAsFixed(1)}%" : "0%";
//               return Text(val, style: const TextStyle(fontSize: 12));
//             },
//           ),
//           ValueListenableBuilder(
//             valueListenable: timeStr,
//             builder: (_, t, __) => Text(t, style: const TextStyle(fontSize: 12)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showBottomSheet(String url, String filename) {
//     showModalBottomSheet(
//       context: context,
//       builder: (_) => Container(
//         padding: const EdgeInsets.all(16),
//         height: 200,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(widget.chapObjList[selectedIndex.value].chapName,
//                 style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             ListTile(
//               leading: const Icon(Icons.download),
//               title: Text("Download"),
//               onTap: () async {
//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('⌛ Downloading "$filename"...')));
//                 final cancelToken = CancelToken();
//                 cancelTokens.add(cancelToken);
//                 final filePath = await downloadAndSaveImageWithProgress(
//                   imageUrl: url,
//                   onProgress: (_, __) {},
//                   cancelToken: cancelToken,
//                 );
//                 await copyToPictures(filePath, filename);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('✅ Downloaded "$filename"')));
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'dart:async';
// import 'dart:io';

// import 'package:ak_nc/components/TwoBtnRow.dart';
// import 'package:ak_nc/db/db.dart';
// import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
// import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
// import 'package:ak_nc/utils/helperFn/copyToPictures.dart';
// import 'package:ak_nc/utils/helperFn/downloadAndSaveImageWithProgress.dart';
// import 'package:ak_nc/utils/helperFn/getFilteredFileName.dart';
// import 'package:ak_nc/utils/models/chapter_obj.dart';
// import 'package:ak_nc/utils/scrappers/main.dart';
// import 'package:battery_plus/battery_plus.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:ak_nc/utils/helperClass/Debouncer.dart';

// class MangaViewerScreen extends StatefulWidget {
//   final int index;
//   final bool isReversed;
//   final List<ChapterObj> chapObjList;

//   MangaViewerScreen({
//     required this.index,
//     required this.isReversed,
//     required this.chapObjList,
//   });

//   @override
//   State<MangaViewerScreen> createState() => _MangaViewerScreenState();
// }

// class _MangaViewerScreenState extends State<MangaViewerScreen> {
//   final Battery _battery = Battery();
//   final debouncer = Debouncer(delay: Duration(milliseconds: 500));
//   // final logger = PersistentLogger();

//   late Timer _timer;
//   late StreamSubscription<BatteryState> _batteryStateSubscription;

//   final ValueNotifier<List<String>?> mangaImgList = ValueNotifier([]);
//   final ValueNotifier<bool> isFetchingListData = ValueNotifier(true);
//   final ValueNotifier<int> selectedIndex = ValueNotifier(0);
//   final ValueNotifier<(int, bool)> batteryStat = ValueNotifier((0, false));
//   final ValueNotifier<String> timeStr = ValueNotifier("");
//   final ValueNotifier<(double, double)> readProgress = ValueNotifier((
//     1.0,
//     0.0,
//   ));

//   final ScrollController _scrollController = ScrollController();

//   final List<CancelToken> cancelTokens = [];

//   Future<void> loadUrlList(int index) async {
//     try {
//       readProgress.value = (1.0, 0.0);
//       isFetchingListData.value = true;
//       ChapterObj chapterObj = widget.chapObjList[index];
//       double chapProgress =
//           (await DatabaseProvider.appDatabase.getChapProgress(
//                     chapterObj.chapId,
//                   ) ??
//                   0)
//               .toDouble();
//       List<String>? imgList =
//           await scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId]!
//               .getImageUrls(chapterObj.chapUrl);

//       if (imgList == null) {
//         mangaImgList.value = null;
//         return;
//       }

//       mangaImgList.value = imgList;

//       await DatabaseProvider.appDatabase.setNCHistory(
//         chapterObj.NCId,
//         chapterObj.chapId,
//         null,
//       );

//       if (chapProgress > 0) {
//         readProgress.value = (100, chapProgress.toDouble());

//         Future.delayed(Duration(milliseconds: 750)).then((dynamic _) {
//           final maxScroll = _scrollController.position.maxScrollExtent;
//           print("----------maxScroll-------$maxScroll");
//           print("----------chapProgress-------$chapProgress");
//           final target = maxScroll * (chapProgress / 100).clamp(0.0, 1.0);
//           print("----------target-------$target");
//           readProgress.value = (
//             _scrollController.position.maxScrollExtent,
//             target,
//           );
//         });
//       }
//     } catch (e) {
//       // logger.error("DB ERROR", e);
//       print(e);
//     } finally {
//       isFetchingListData.value = false;
//     }
//   }

//   void showBottomSheet(String url, String filename) {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return Container(
//           padding: EdgeInsets.all(16),
//           height: 300,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 widget.chapObjList[widget.index].chapName,
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               ListTile(
//                 leading: Icon(Icons.share),
//                 title: Text("Download"),
//                 onTap: () async {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('⌛ Downloading image "$filename"')),
//                   );
//                   CancelToken cancelToken = CancelToken();
//                   cancelTokens.add(cancelToken);
//                   final filePath = await downloadAndSaveImageWithProgress(
//                     imageUrl: url,
//                     onProgress: (r, t) {},
//                     cancelToken: cancelToken,
//                   );
//                   await copyToPictures(filePath, filename);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('✅ Downloaded image "$filename"')),
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Future<void> moveToA() async {
//     if (selectedIndex.value < (widget.chapObjList.length - 1)) {
//       selectedIndex.value = selectedIndex.value + 1;
//       isFetchingListData.value = true;
//       await loadUrlList(selectedIndex.value);
//       _scrollController.animateTo(
//         0.0,
//         duration: Duration(microseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }

//   Future<void> moveToB() async {
//     if (selectedIndex.value > 1) {
//       selectedIndex.value = selectedIndex.value - 1;
//       isFetchingListData.value = true;
//       await loadUrlList(selectedIndex.value);
//       _scrollController.animateTo(
//         0.0,
//         duration: Duration(microseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }

//   Future<void> next() async {
//     if (widget.isReversed) {
//       await moveToB();
//     } else {
//       await moveToA();
//     }
//   }

//   Future<void> previous() async {
//     if (widget.isReversed) {
//       await moveToA();
//     } else {
//       await moveToB();
//     }
//   }

//   void loadBatteryData() async {
//     batteryStat.value = (
//       await _battery.batteryLevel,
//       await _battery.batteryState == BatteryState.charging,
//     );
//     _batteryStateSubscription = _battery.onBatteryStateChanged.listen((
//       BatteryState batteryState,
//     ) async {
//       batteryStat.value = (
//         await _battery.batteryLevel,
//         batteryState == BatteryState.charging,
//       );
//     });
//   }

//   void setTime() {
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       final now = DateTime.now();
//       timeStr.value = DateFormat('hh:mm a').format(now);
//     });

//     final now = DateTime.now();
//     timeStr.value = DateFormat('hh:mm a').format(now);
//   }

//   void setReadingProgressVal() {
//     readProgress.value = (
//       _scrollController.position.maxScrollExtent,
//       _scrollController.position.pixels,
//     );
//     double progress =
//         ((_scrollController.position.pixels /
//             _scrollController.position.maxScrollExtent) *
//         100);
//     ChapterObj chapterObj = widget.chapObjList[selectedIndex.value];
//     DatabaseProvider.appDatabase.setNCHistory(
//       chapterObj.NCId,
//       chapterObj.chapId,
//       progress.toInt(),
//     );
//   }

//   @override
//   void initState() {
//     super.initState();
//     // Enter full screen
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     loadUrlList(widget.index);
//     selectedIndex.value = widget.index;
//     loadBatteryData();
//     setTime();
//     _scrollController.addListener(() {
//       debouncer.run((value) {
//         setReadingProgressVal();
//       }, null);
//     });
//   }

//   @override
//   void dispose() {
//     // Exit full screen
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     _timer.cancel();
//     _batteryStateSubscription.cancel();
//     for (var cancelToken in cancelTokens) {
//       cancelToken.cancel();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     ChapterObj chapterObj = widget.chapObjList[widget.index];
//     Scrapper? scr =
//         scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
//     String referer = scr?.baseUrl != null
//         ? "${scr?.baseUrl}/"
//         : "https://google.com/";
//     double screenWidth = MediaQuery.of(context).size.width;
//     return Scaffold(
//       // appBar: AppBar(title: Text(widget.chapObjList[widget.index].chapName)),
//       body: LayoutBuilder(
//         builder: (context, container) {
//           return ValueListenableBuilder(
//             valueListenable: isFetchingListData,
//             builder: (isFetchingListDataCtx, isFetchingListDataValue, _) {
//               if (isFetchingListDataValue) {
//                 return Container(
//                   width: container.maxWidth,
//                   height: container.maxWidth,
//                   child: Padding(
//                     padding: EdgeInsetsGeometry.all(20),
//                     child: Column(
//                       children: [
//                         CircularProgressIndicator(),
//                         Text('Loading image list'),
//                       ],
//                     ),
//                   ),
//                 );
//               }
//               return ValueListenableBuilder(
//                 valueListenable: mangaImgList,
//                 builder: (context, value, _) {
//                   if (value == null) {
//                     return Text("Unable to fetch image list");
//                   }
//                   return Column(
//                     children: [
//                       Expanded(
//                         child: ListView(
//                           controller: _scrollController,
//                           children: [
//                             SizedBox(height: 20),
//                             ValueListenableBuilder(
//                               valueListenable: selectedIndex,
//                               builder: (ctx, selectedIndex, _) {
//                                 return ButtonRow(
//                                   button2Text: "Next",
//                                   button1Text: "Previous",
//                                   onButton1Tap: previous,
//                                   onButton2Tap: next,
//                                   isBtn1Show: selectedIndex > 0,
//                                   isBtn2Show:
//                                       selectedIndex <
//                                       widget.chapObjList.length - 1,
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 20),
//                             ...List.generate(value.length, (index) {
//                               return InteractiveViewer(
//                                 panEnabled: true,
//                                 minScale: 0.5,
//                                 maxScale: 4.0,
//                                 child: AspectRatioImage(
//                                   url: value[index],
//                                   referer: referer,
//                                   onTap: showBottomSheet,
//                                   screenWidth: screenWidth,
//                                   cancelTokenCb: (token) {
//                                     cancelTokens.add(token);
//                                   },
//                                 ),
//                               );
//                             }),
//                             ValueListenableBuilder(
//                               valueListenable: selectedIndex,
//                               builder: (ctx, selectedIndex, _) {
//                                 return ButtonRow(
//                                   button2Text: "Next",
//                                   button1Text: "Previous",
//                                   onButton1Tap: previous,
//                                   onButton2Tap: next,
//                                   isBtn1Show: selectedIndex > 0,
//                                   isBtn2Show:
//                                       selectedIndex <
//                                       widget.chapObjList.length - 1,
//                                 );
//                               },
//                             ),
//                             SizedBox(height: 20),
//                           ],
//                         ),
//                       ),
//                       Container(
//                         // color: Colors.blue,
//                         padding: EdgeInsets.symmetric(
//                           vertical: 4,
//                           horizontal: 16,
//                         ),
//                         width: double.infinity,
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             ValueListenableBuilder(
//                               valueListenable: batteryStat,
//                               builder: (ctx, batteryStat, _) {
//                                 var (int bLevel, bool isCharging) = batteryStat;
//                                 return Row(
//                                   children: [
//                                     Icon(
//                                       isCharging
//                                           ? Icons.battery_charging_full
//                                           : Icons.battery_full,
//                                       size: 14,
//                                     ),
//                                     Text(
//                                       "$bLevel%",
//                                       style: TextStyle(fontSize: 12),
//                                     ),
//                                   ],
//                                 );
//                               },
//                             ),
//                             ValueListenableBuilder(
//                               valueListenable: readProgress,
//                               builder: (ctx, readProgress, _) {
//                                 var (double total, double progress) =
//                                     readProgress;
//                                 String val = "0%";
//                                 if (progress > 0) {
//                                   val =
//                                       '${((progress / total) * 100).toStringAsFixed(1)}%';
//                                 }
//                                 return Text(
//                                   val,
//                                   style: TextStyle(fontSize: 12),
//                                 );
//                                 // return Text(
//                                 //   `${progress / total}`,
//                                 //   style: TextStyle(fontSize: 12),
//                                 // );
//                               },
//                             ),
//                             ValueListenableBuilder(
//                               valueListenable: timeStr,
//                               builder: (ctx, timeStr, _) {
//                                 return Text(
//                                   timeStr,
//                                   style: TextStyle(fontSize: 12),
//                                 );
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// class AspectRatioImage extends StatelessWidget {
//   final String url;
//   final String referer;
//   final Function(String url, String fileName) onTap;
//   final double screenWidth;
//   final Function(CancelToken token) cancelTokenCb;

//   const AspectRatioImage({
//     required this.url,
//     required this.referer,
//     required this.onTap,
//     required this.screenWidth,
//     required this.cancelTokenCb,
//     super.key,
//   });

//   Future<String> _loadImg(Function(double) onProgress) async {
//     // final filename = url.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '');

//     CancelToken cancelToken = CancelToken();
//     cancelTokenCb(cancelToken);
//     return await downloadAndSaveImageWithProgress(
//       imageUrl: url,
//       onProgress: (r, t) {
//         onProgress(r / t);
//       },
//       cancelToken: cancelToken,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final progressNotifier = ValueNotifier<double>(0);

//     return GestureDetector(
//       onTap: () => onTap(url, getFilteredFileName(url)),
//       child: FutureBuilder<String>(
//         future: _loadImg((p) => progressNotifier.value = p),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Padding(
//               padding: const EdgeInsets.symmetric(
//                 vertical: 100,
//                 horizontal: 20,
//               ),
//               child: ValueListenableBuilder<double>(
//                 valueListenable: progressNotifier,
//                 builder: (context, progress, _) {
//                   return Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       CircularProgressIndicator(value: progress),
//                       const SizedBox(height: 8),
//                       Text('${(progress * 100).toStringAsFixed(1)}%'),
//                     ],
//                   );
//                 },
//               ),
//             );
//           } else if (snapshot.hasError) {
//             return const Icon(Icons.error, size: 48, color: Colors.red);
//           } else {
//             return ConstrainedBox(
//               constraints: BoxConstraints(minHeight: 100),
//               child: Image.file(File(snapshot.data!), fit: BoxFit.cover),
//             );
//           }
//         },
//       ),
//     );
//   }
// }

// class DownloadQueue {
//   static final _queue = <Future>[];
//   static const maxConcurrent = 3;

//   static Future<T> enqueue<T>(Future<T> Function() task) async {
//     while (_queue.length >= maxConcurrent) {
//       await Future.any(_queue);
//     }
//     final future = task();
//     _queue.add(future);
//     future.whenComplete(() => _queue.remove(future));
//     return future;
//   }
// }
