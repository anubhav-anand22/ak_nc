import 'package:ak_nc/components/FavBtn.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/manga_viewer_screen.dart';
import 'package:ak_nc/screens/novel_viewer_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/helperClass/DownloadAndDeleteComic.dart';
import 'package:ak_nc/utils/helperClass/DownloadAndDeleteNovel.dart';
import 'package:ak_nc/utils/helperClass/ExpandableText.dart';
import 'package:ak_nc/utils/helperFn/showTxtInpDialog.dart';
import 'package:ak_nc/utils/models/ChapterObjWithGlobalKey.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
// needed for PopScope and related APIs
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
// import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class InfoScreen extends StatefulWidget {
  final Scrapper_basic_obj simpleInitData;
  final String? openChapId;

  const InfoScreen({super.key, required this.simpleInitData, this.openChapId});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  bool firstInit = true;
  bool isLoading = true;
  NCObj? ncObj;
  // List<ChapterObj> chapObjList = [];
  ValueNotifier<List<ChapterObjWithGlobalKey<_ChapTileItemState>>> chapObjList =
      ValueNotifier([]);
  ValueNotifier<bool> showUpArrow = ValueNotifier(false);
  // final RefreshController _refreshController = RefreshController();
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();
  final ValueNotifier<bool> isFav = ValueNotifier(true);
  final ValueNotifier<List<int>> selected = ValueNotifier([]);

  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  bool sortAsc = true;

  void goToTopIndicatorListenr() {
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    final minIndex = positions
        .where((item) => item.itemLeadingEdge >= 0)
        .map((item) => item.index)
        .fold<int?>(
          null,
          (prev, curr) => prev == null ? curr : (curr < prev ? curr : prev),
        );

    showUpArrow.value = (minIndex ?? 0) > 5;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      _refreshKey.currentState?.show();

      _itemPositionsListener.itemPositions.addListener(goToTopIndicatorListenr);
    });
  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(
      goToTopIndicatorListenr,
    );
    super.dispose();
  }

  void _scrollToTop() {
    _itemScrollController.scrollTo(
      index: 0,
      duration: Duration(milliseconds: 500),
    );
  }

  void _scrollToCurrentChap() {
    String? lastReadChapId = ncObj?.lastReadChapId;

    if (lastReadChapId != null) {
      int index = chapObjList.value.indexWhere(
        (e) => e.chapObj.chapId == lastReadChapId,
      );

      if (index != -1) {
        _itemScrollController.scrollTo(
          index: index,
          duration: Duration(milliseconds: 500),
        );
      }
    }
  }

  Future<void> loadData(bool isLatest) async {
    try {
      setState(() => isLoading = true);
      final infoPageData =
          await scrappers[widget.simpleInitData.scrapperNCType]![widget
                  .simpleInitData
                  .scrapperId]
              ?.getInfoPageData(widget.simpleInitData.link, isLatest);

      if (infoPageData == null) return;

      final isfav = await DatabaseProvider.appDatabase.getIsNCFav(
        infoPageData.ncObj.NCId,
      );

      List<ChapterObj> list = infoPageData.chapObjList;

      list.sort((a, b) => a.chapSortNum.compareTo(b.chapSortNum));

      if (sortAsc) {
        list = list.reversed.toList();
      }

      List<ChapterObjWithGlobalKey<_ChapTileItemState>> newList = list
          .map(
            (e) => ChapterObjWithGlobalKey<_ChapTileItemState>(
              chapObj: e,
              globalKey: GlobalKey(),
            ),
          )
          .toList();

      setState(() {
        isLoading = false;
        ncObj = infoPageData.ncObj;
        chapObjList.value = newList;
        isFav.value = isfav;
      });

      if (widget.openChapId != null) {
        int index = infoPageData.chapObjList.indexWhere(
          (e) => e.chapId == widget.openChapId,
        );
        if (index != -1) {
          await Future.delayed(Duration(microseconds: 500));
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) {
                  return navigationBuilder(
                    index,
                    infoPageData.chapObjList[0].scrapperNCType,
                    infoPageData.chapObjList,
                  );
                },
              ),
            );
          }
        }
      }

      await DatabaseProvider.appDatabase.setNCHistory(
        infoPageData.ncObj.NCId,
        null,
        null,
      );

      // Navigator.of(context).push(
      //   MaterialPageRoute(builder: (context) => ),
      // );
    } catch (e) {
      setState(() {
        isLoading = false;
        ncObj = null;
        chapObjList.value = [];
      });
    } finally {
      // _refreshController.refreshCompleted();
    }
  }

  void _openExternal() async {
    if (ncObj?.NCInfoPageLink == null) return;
    await launchUrl(
      Uri.parse(ncObj!.NCInfoPageLink),
      mode: LaunchMode.externalApplication,
    );
  }

  void _favHandler(bool val) async {
    if (ncObj?.NCId == null) return;

    await DatabaseProvider.appDatabase.setNCFav(ncObj!.NCId, val);
  }

  Widget navigationBuilder(
    int index,
    MainNCTypes scrapperNCType,
    List<ChapterObj> chapObjList,
  ) {
    if (ncObj != null) {
      ncObj = ncObj?.copyWith(
        lastReadAt: DateTime.now(),
        lastReadChapId: chapObjList[index].chapId,
      );
    }
    if (scrapperNCType == MainNCTypes.COMIC) {
      return MangaViewerScreen(
        chapObjList: chapObjList,
        index: index,
        isReversed: !sortAsc,
      );
    } else {
      return NovelViewerScreen(
        index: index,
        isReversed: !sortAsc,
        chapObjList: chapObjList,
      );
    }
  }

  void toggleSelection(int index, List<int> selectedS) {
    if (selectedS.contains(index)) {
      selected.value = selectedS.where((i) => i != index).toList();
    } else {
      selected.value = [...selectedS, index];
    }
  }

  void openLastReadChap() {
    if (ncObj == null) return;
    String? lastReadChapId = ncObj?.lastReadChapId;
    int index = 0;

    if (lastReadChapId != null) {
      int i = chapObjList.value.indexWhere(
        (e) => e.chapObj.chapId == lastReadChapId,
      );

      if (i != -1) {
        index = i;
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return navigationBuilder(
            index,
            ncObj!.scrapperNCType,
            chapObjList.value.map((e) => e.chapObj).toList(),
          );
        },
      ),
    );
  }

  bool isDownloadingUsingQue = false;
  void downloadViaQue(List<int> indexes) async {
    try {
      if (isDownloadingUsingQue) return;
      setState(() => isDownloadingUsingQue = true);
      for (var index in indexes) {
        chapObjList.value[index].globalKey.currentState?.isDownloading = true;
      }
      for (var index in indexes) {
        await chapObjList.value[index].globalKey.currentState
            ?.downloadHandler();
      }
      selected.value = [];
    } catch (e) {
      print(e);
    } finally {
      setState(() => isDownloadingUsingQue = false);
    }
  }

  bool isDeletingUsingQue = false;
  void deleteViaQue(List<int> indexes) async {
    try {
      if (isDeletingUsingQue) return;
      setState(() => isDeletingUsingQue = true);
      for (var index in indexes) {
        chapObjList.value[index].globalKey.currentState?.isDownloading = true;
      }
      for (var index in indexes) {
        await chapObjList.value[index].globalKey.currentState
            ?.deleteDownloadHandler();
      }
      selected.value = [];
    } catch (e) {
      print(e);
    } finally {
      setState(() => isDeletingUsingQue = false);
    }
  }

  void sortList(bool sortAsc) {
    List<ChapterObjWithGlobalKey<_ChapTileItemState>> list = [
      ...chapObjList.value,
    ];
    list.sort((a, b) => a.chapObj.chapSortNum.compareTo(b.chapObj.chapSortNum));
    if (sortAsc) {
      list = list.reversed.toList();
    }
    chapObjList.value = list;
  }

  List<int> getIndexesForNext(int len) {
    if (ncObj == null || ncObj?.lastReadChapId == null) return [];
    final currentIndex = chapObjList.value.indexWhere(
      (e) => e.chapObj.chapId == ncObj!.lastReadChapId,
    );
    List<int> out = [];
    if (sortAsc) {
      for (var i = currentIndex + 1; i < currentIndex + (len + 1); i++) {
        out.add(i);
      }
    } else {
      for (var i = currentIndex - 1; i > currentIndex - (len + 1); i--) {
        out.add(i);
      }
    }
    print(out);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
    void deSelect() {
      selected.value = [];
    }

    return ValueListenableBuilder(
      valueListenable: chapObjList,
      builder: (context, chapObjListS, _) {
        return ValueListenableBuilder(
          valueListenable: selected,
          builder: (context, selectedS, _) {
            return Scaffold(
              floatingActionButton: ValueListenableBuilder(
                valueListenable: showUpArrow,
                builder: (context, showUpArrowS, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FloatingActionButton.small(
                        onPressed: _scrollToCurrentChap,
                        elevation: 1,
                        backgroundColor: appColors.primary,
                        child: Icon(FontAwesomeIcons.crosshairs),
                      ),
                      SizedBox(height: 12),
                      FloatingActionButton(
                        elevation: 1,
                        backgroundColor: appColors.primary,
                        onPressed: () {
                          if (showUpArrowS) {
                            _scrollToTop();
                          } else {
                            openLastReadChap();
                          }
                        },
                        child: showUpArrowS
                            ? Icon(
                                Icons.arrow_upward,
                                color: appColors.primaryTxt,
                              )
                            : Icon(
                                Icons.play_arrow,
                                color: appColors.primaryTxt,
                              ), // or any other icon
                      ),
                    ],
                  );
                },
              ),

              appBar: AppBar(
                leading: selectedS.isEmpty ? BackButton() : SizedBox.shrink(),
                title: Text(widget.simpleInitData.name),
                actions: [
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          PopupMenuButton(
                            icon: isDownloadingUsingQue || isDeletingUsingQue
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(),
                                      ),
                                    ],
                                  )
                                : Icon(Icons.download, color: appColors.txt),
                            onSelected: (value) {
                              if (isDeletingUsingQue || isDownloadingUsingQue) {
                                return;
                              }
                              if (value == "DS") {
                                downloadViaQue(selectedS);
                              } else if (value == "DA") {
                                downloadViaQue(
                                  List.generate(chapObjListS.length, (i) => i),
                                );
                              } else if (value == "D5") {
                                downloadViaQue(getIndexesForNext(5));
                              } else if (value == "D10") {
                                downloadViaQue(getIndexesForNext(10));
                              } else if (value == "D20") {
                                downloadViaQue(getIndexesForNext(20));
                              } else if (value == "D50") {
                                downloadViaQue(getIndexesForNext(50));
                              } else if (value == "DES") {
                                deleteViaQue(selectedS);
                              } else if (value == "DEA") {
                                deleteViaQue(
                                  List.generate(chapObjListS.length, (i) => i),
                                );
                              }
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(
                                value: "DS",
                                child: Text("Download selected"),
                              ),
                              PopupMenuItem(
                                value: "DA",
                                child: Text("Download all"),
                              ),
                              PopupMenuItem(
                                value: "D5",
                                child: Text("Download next 5"),
                              ),
                              PopupMenuItem(
                                value: "D10",
                                child: Text("Download next 10"),
                              ),
                              PopupMenuItem(
                                value: "D20",
                                child: Text("Download next 20"),
                              ),
                              PopupMenuItem(
                                value: "D50",
                                child: Text("Download next 50"),
                              ),
                              PopupMenuItem(
                                value: "DES",
                                child: Text("Delete selected"),
                              ),
                              PopupMenuItem(
                                value: "DEA",
                                child: Text("Delete all"),
                              ),
                            ],
                          ),
                          ...(selectedS.isNotEmpty
                              ? [
                                  // IconButton(
                                  //   onPressed: () {
                                  //     downloadViaQue(selectedS);
                                  //   },
                                  //   icon: const Icon(Icons.download),
                                  // ),
                                  IconButton(
                                    onPressed: () =>
                                        selected.value = List.generate(
                                          chapObjListS.length,
                                          (x) => x,
                                        ),
                                    icon: const Icon(Icons.select_all),
                                  ),
                                  IconButton(
                                    onPressed: () => selected.value = [],
                                    icon: const Icon(Icons.deselect),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      selected.value =
                                          List.generate(
                                                chapObjListS.length,
                                                (x) => x,
                                              )
                                              .where(
                                                (x) => !selectedS.contains(x),
                                              )
                                              .toList();
                                    },
                                    icon: const Icon(Icons.flip),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        selected.value = List.generate(
                                          chapObjListS.length - selectedS[0],
                                          (x) => x + selectedS[0],
                                        ),
                                    icon: const Icon(Icons.keyboard_arrow_down),
                                  ),
                                  IconButton(
                                    onPressed: () => selected.value =
                                        List.generate(selectedS[0], (x) => x),
                                    icon: const Icon(Icons.keyboard_arrow_up),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      List<String> chapIdList = [];
                                      final chapList = [...chapObjListS];
                                      for (var entry
                                          in chapObjListS.asMap().entries) {
                                        if (selectedS.contains(entry.key)) {
                                          chapIdList.add(
                                            entry.value.chapObj.chapId,
                                          );
                                          final chapObj = chapList[entry.key]
                                              .chapObj
                                              .copyWith(progress: 100);
                                          chapList[entry
                                              .key] = ChapterObjWithGlobalKey(
                                            chapObj: chapObj,
                                            globalKey:
                                                chapList[entry.key].globalKey,
                                          );
                                        }
                                      }
                                      await DatabaseProvider.appDatabase
                                          .markChaptersAsComplete(chapIdList);
                                      chapObjList.value = chapList;
                                      deSelect();
                                    },
                                    icon: const Icon(Icons.done),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      List<String> chapIdList = [];
                                      final chapList = [...chapObjListS];
                                      for (var entry
                                          in chapObjListS.asMap().entries) {
                                        if (selectedS.contains(entry.key)) {
                                          chapIdList.add(
                                            entry.value.chapObj.chapId,
                                          );
                                          final chapObj = chapList[entry.key]
                                              .chapObj
                                              .copyWith(progress: 0);
                                          chapList[entry
                                              .key] = ChapterObjWithGlobalKey(
                                            chapObj: chapObj,
                                            globalKey:
                                                chapList[entry.key].globalKey,
                                          );
                                        }
                                      }
                                      await DatabaseProvider.appDatabase
                                          .markChaptersAsUncompleted(
                                            chapIdList,
                                          );
                                      chapObjList.value = chapList;
                                      deSelect();
                                    },
                                    icon: Icon(Icons.close),
                                  ),
                                ]
                              : []),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              body: RefreshIndicator(
                key: _refreshKey,
                onRefresh: () async {
                  await loadData(!firstInit);
                  if (firstInit) setState(() => firstInit = false);
                },
                child: isLoading
                    ? Center(child: CircularProgressIndicator())
                    : PopScope<Object?>(
                        canPop: selected
                            .value
                            .isEmpty, // Set to false to prevent popping
                        onPopInvokedWithResult:
                            (bool didPop, Object? result) async {
                              if (!didPop) {
                                selected.value = [];
                              }
                              return;
                            },
                        child: ScrollablePositionedList.builder(
                          itemScrollController: _itemScrollController,
                          itemPositionsListener: _itemPositionsListener,
                          itemCount: chapObjListS.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Hero(
                                            tag:
                                                widget.simpleInitData.thumbnail,
                                            child: CachedNetworkImage(
                                              httpHeaders: {
                                                "Referer":
                                                    "${scrappers[ncObj?.scrapperNCType]?[ncObj?.scrapperId]?.baseUrl}/",
                                                "User-Agent":
                                                    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                                                "Accept":
                                                    "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                                              },
                                              fit: BoxFit.cover,
                                              imageUrl:
                                                  ncObj?.thumbnail ??
                                                  widget
                                                      .simpleInitData
                                                      .thumbnail,
                                              width: 120,
                                              height: 160,
                                              progressIndicatorBuilder:
                                                  (context, url, progress) =>
                                                      CircularProgressIndicator(
                                                        value:
                                                            progress.progress,
                                                      ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      Icon(Icons.error),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              InkWell(
                                                onLongPress: () {
                                                  Clipboard.setData(
                                                    ClipboardData(
                                                      text:
                                                          ncObj?.title ??
                                                          widget
                                                              .simpleInitData
                                                              .name,
                                                    ),
                                                  );
                                                  Fluttertoast.showToast(
                                                    msg:
                                                        "copyed name to clipboard",
                                                  );
                                                },
                                                child: Text(
                                                  ncObj?.title ??
                                                      widget
                                                          .simpleInitData
                                                          .name,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                              ),
                                              if (ncObj?.author != null)
                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons.person,
                                                      size: 16,
                                                    ),
                                                    SizedBox(width: 5),
                                                    Expanded(
                                                      child: Text(
                                                        ncObj!.author!,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              Row(
                                                children: [
                                                  Icon(Icons.book, size: 16),
                                                  SizedBox(width: 5),
                                                  Expanded(
                                                    child: Text(
                                                      '${ncObj?.scrapperNCType.name}.${ncObj?.scrapperId}',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (ncObj?.status?.name != null)
                                                Row(
                                                  children: [
                                                    Icon(Icons.edit, size: 16),
                                                    SizedBox(width: 5),
                                                    Text(ncObj!.status!.name),
                                                  ],
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    Wrap(
                                      spacing: 6,
                                      children: (ncObj?.tags?.split(",") ?? [])
                                          .map(
                                            (tag) =>
                                                Chip(label: Text(tag.trim())),
                                          )
                                          .toList(),
                                    ),
                                    SizedBox(height: 10),
                                    ExpandableText(
                                      text: ncObj?.description ?? "",
                                      btnTxtstyle: TextStyle(
                                        color: appColors.primary,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          // child: FavBtn(isFav: isFav, onChange: _favHandler),
                                          child: FavBtn(
                                            isFav: isFav,
                                            onChange: _favHandler,
                                            appColors: appColors,
                                          ),
                                          // child: Container(
                                          //   // padding: EdgeInsets.symmetric(vertical: 8),
                                          //   decoration: BoxDecoration(
                                          //     color: appColors.primary,
                                          //     borderRadius:
                                          //         BorderRadius.circular(30),
                                          //   ),
                                          //   alignment: Alignment.center,
                                          //   child: ,
                                          // ),
                                        ),
                                        // FavBtn(isFav: isFav, onChange: _favHandler),
                                        IconButton(
                                          onPressed: _openExternal,
                                          icon: Chip(
                                            label: Icon(
                                              Icons.public,
                                              color: appColors.primaryTxt,
                                            ),
                                            backgroundColor: appColors.primary,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {},
                                          icon: Chip(
                                            label: Icon(
                                              Icons.swap_calls,
                                              color: appColors.primaryTxt,
                                            ),
                                            backgroundColor: appColors.primary,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            String? searchTxt =
                                                await showTxtInpDialog(
                                                  context: context,
                                                  title: "Search chapter list",
                                                  hint: "Search",
                                                  okBtnTxt: "Search",
                                                );
                                            if (searchTxt == null) return;
                                            await Future.delayed(
                                              Duration(milliseconds: 500),
                                            );
                                            int index = chapObjListS.indexWhere(
                                              (x) => x.chapObj.chapName
                                                  .toLowerCase()
                                                  .contains(
                                                    searchTxt
                                                        .trim()
                                                        .toLowerCase(),
                                                  ),
                                            );
                                            if (index == -1) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'No chapter name matched the input',
                                                  ),
                                                ),
                                              );
                                            } else {
                                              await Future.delayed(
                                                Duration(milliseconds: 500),
                                              );
                                              _itemScrollController.scrollTo(
                                                index: index + 1,
                                                duration: Duration(
                                                  milliseconds: 500,
                                                ),
                                                curve: Curves.easeInOut,
                                              );
                                            }
                                          },
                                          icon: Chip(
                                            label: Icon(
                                              Icons.search,
                                              color: appColors.primaryTxt,
                                            ),
                                            backgroundColor: appColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Total: ${chapObjList.value.fold(0, (prev, item) => prev + (item.chapObj.progress > 95 ? 1 : 0))}/${chapObjListS.length} chapters',
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              sortAsc = !sortAsc;
                                            });
                                            sortList(sortAsc);
                                          },
                                          icon: Icon(
                                            sortAsc
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                  ],
                                ),
                              );
                            } else {
                              index = index - 1;
                              final appColors = Theme.of(
                                context,
                              ).extension<AppThemeExtension>()!.colors;
                              final chapter = chapObjListS[index];
                              final dateStr =
                                  chapter.chapObj.releaseDate != null
                                  ? DateFormat(
                                      'dd-MM-yy hh:mm a',
                                    ).format(chapter.chapObj.releaseDate!)
                                  : null;

                              return ChapTileItem(
                                key: chapter.globalKey,
                                toggleSelection: toggleSelection,
                                index: index,
                                selectedS: selectedS,
                                selected: selected,
                                navigationBuilder: navigationBuilder,
                                appColors: appColors,
                                chapObjListS: chapObjListS,
                                chapter: chapter,
                                dateStr: dateStr,
                                isCurrentChap:
                                    chapter.chapObj.chapId ==
                                    (ncObj?.lastReadChapId ?? ""),
                              );
                            }
                          },
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

class ChapTileItem extends StatefulWidget {
  final void Function(int, List<int>) toggleSelection;
  final int index;
  final ValueNotifier<List<int>> selected;
  final List<int> selectedS;
  final Widget Function(int, MainNCTypes, List<ChapterObj>) navigationBuilder;
  final List<ChapterObjWithGlobalKey> chapObjListS;
  final ChapterObjWithGlobalKey chapter;
  final String? dateStr;
  final AppColors appColors;
  final bool isCurrentChap;

  const ChapTileItem({
    required this.toggleSelection,
    required this.index,
    required this.selected,
    required this.selectedS,
    required this.navigationBuilder,
    required this.chapObjListS,
    required this.chapter,
    required this.dateStr,
    required this.appColors,
    required this.isCurrentChap,
    super.key,
  });

  @override
  State<ChapTileItem> createState() => _ChapTileItemState();
}

class _ChapTileItemState extends State<ChapTileItem> {
  bool isDownloaded = false;
  bool isDownloading = false;
  double downloadProgress = 0.0;
  List<CancelToken> cancelTokens = [];

  Future<void> downloadHandler() async {
    final dl = widget.chapter.chapObj.scrapperNCType == MainNCTypes.NOVEL
        ? DownloadAndDeleteNovel().download
        : DownloadAndDeleteComic().download;
    setState(() {
      isDownloaded = false;
      isDownloading = true;
      downloadProgress = 0.0;
    });
    final cancelToken = CancelToken();
    cancelTokens.add(cancelToken);
    await dl(
      cancelToken: cancelToken,
      chapObj: widget.chapter.chapObj,
      onDownloadComplete: () {
        setState(() {
          isDownloaded = true;
          isDownloading = false;
          downloadProgress = 100;
        });
      },
      onDownloadError: () {
        setState(() {
          isDownloaded = false;
          isDownloading = false;
          downloadProgress = 0.0;
        });
      },
      onDownloadProgress: (progress) {
        setState(() {
          isDownloaded = false;
          isDownloading = true;
          downloadProgress = progress;
        });
      },
      onCanceled: () {
        setState(() {
          isDownloaded = false;
          isDownloading = false;
          downloadProgress = 0;
        });
      },
    );
    // if (widget.chapter.scrapperNCType == MainNCTypes.NOVEL) {
    //   setState(() {
    //     isDownloaded = false;
    //     isDownloading = true;
    //     downloadProgress = 0.0;
    //   });
    //   DownloadAndDeleteNovel().download(
    //     chapObj: widget.chapter,
    //     onDownloadComplete: () {
    //       setState(() {
    //         isDownloaded = true;
    //         isDownloading = false;
    //         downloadProgress = 100;
    //       });
    //     },
    //     onDownloadError: () {
    //       setState(() {
    //         isDownloaded = false;
    //         isDownloading = false;
    //         downloadProgress = 0.0;
    //       });
    //     },
    //     onDownloadProgress: (progress) {
    //       setState(() {
    //         isDownloaded = false;
    //         isDownloading = true;
    //         downloadProgress = progress;
    //       });
    //     },
    //   );
    // } else {
    //   setState(() {
    //     isDownloaded = false;
    //     isDownloading = true;
    //     downloadProgress = 0.0;
    //   });
    //   DownloadAndDeleteComic().download(
    //     chapObj: widget.chapter,
    //     onDownloadComplete: () {
    //       setState(() {
    //         isDownloaded = true;
    //         isDownloading = false;
    //         downloadProgress = 100;
    //       });
    //     },
    //     onDownloadError: () {
    //       setState(() {
    //         isDownloaded = false;
    //         isDownloading = false;
    //         downloadProgress = 0.0;
    //       });
    //     },
    //     onDownloadProgress: (progress) {
    //       setState(() {
    //         isDownloaded = false;
    //         isDownloading = true;
    //         downloadProgress = progress;
    //       });
    //     },
    //   );
    // }
  }

  Future<void> deleteDownloadHandler() async {
    setState(() {
      isDownloaded = false;
      isDownloading = true;
      downloadProgress = 0;
    });
    final del = widget.chapter.chapObj.scrapperNCType == MainNCTypes.NOVEL
        ? DownloadAndDeleteNovel().delete
        : DownloadAndDeleteComic().delete;
    await del(
      chapObj: widget.chapter.chapObj,
      onDeleteDownloadComplete: () {
        setState(() {
          isDownloaded = false;
          isDownloading = false;
          downloadProgress = 0;
        });
      },
      onDeleteDownloadError: () {
        setState(() {
          isDownloaded = true;
          isDownloading = false;
        });
      },
    );
  }

  void cancelDownload() {
    setState(() {
      isDownloaded = false;
      isDownloading = false;
      downloadProgress = 0;
    });
    for (var cancelToken in cancelTokens) {
      cancelToken.cancel();
    }
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      isDownloaded = widget.chapter.chapObj.isDownloaded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onLongPress: () {
        widget.toggleSelection(widget.index, widget.selectedS);
      },
      tileColor: widget.isCurrentChap ? widget.appColors.card : null,
      onTap: () {
        if (widget.selected.value.isEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) {
                return widget.navigationBuilder(
                  widget.index,
                  widget.chapObjListS[0].chapObj.scrapperNCType,
                  widget.chapObjListS.map((e) => e.chapObj).toList(),
                );
              },
            ),
          );
        } else {
          widget.toggleSelection(widget.index, widget.selectedS);
        }
      },
      selected: widget.selectedS.contains(widget.index),
      selectedTileColor: Colors.blue.withOpacity(0.2),
      leading: widget.chapter.chapObj.progress > 95
          ? Icon(Icons.check_circle_outline)
          : null,
      title: Text(
        '${widget.chapter.chapObj.progress > 2 ? '(${widget.chapter.chapObj.progress}%) ' : ''}${widget.chapter.chapObj.chapName}',
        style: TextStyle(
          color: widget.appColors.cardTxt,
          fontWeight: widget.isCurrentChap
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
      subtitle:
          widget.chapter.chapObj.providerName != null || widget.dateStr != null
          ? Text(
              '${widget.chapter.chapObj.providerName ?? ''}\n${widget.dateStr}',
              style: TextStyle(
                color: widget.appColors.cardTxt,
                fontWeight: widget.isCurrentChap
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
              textScaler: TextScaler.linear(0.8),
            )
          : null,
      dense: true,
      trailing: IconButton(
        onPressed: () {
          if (isDownloaded) {
            deleteDownloadHandler();
          } else if (isDownloading) {
            cancelDownload();
          } else {
            downloadHandler();
          }

          // Fluttertoast.showToast(
          //   msg: "Not implemented yet!",
          // );
        },
        icon: isDownloading
            ? downloadProgress == 0
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: widget.appColors.cardTxt,
                      ),
                    )
                  : SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        value: downloadProgress / 100,
                        color: widget.appColors.cardTxt,
                      ),
                    )
            : isDownloaded
            ? Icon(Icons.delete_forever, color: widget.appColors.cardTxt)
            : Icon(Icons.download, color: widget.appColors.cardTxt),
      ),
    );
  }
}
