import 'package:ak_nc/components/FavBtn.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/manga_viewer_screen.dart';
import 'package:ak_nc/screens/novel_viewer_screen.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/helperClass/ExpandableText.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/widgets.dart'; // needed for PopScope and related APIs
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
  List<ChapterObj> chapObjList = [];
  // final RefreshController _refreshController = RefreshController();
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();
  final ValueNotifier<bool> isFav = ValueNotifier(true);
  final ValueNotifier<List<int>> selected = ValueNotifier([]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      _refreshKey.currentState?.show();
    });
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

      setState(() {
        isLoading = false;
        ncObj = infoPageData.ncObj;
        chapObjList = infoPageData.chapObjList;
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
        chapObjList = [];
      });
    } finally {
      // _refreshController.refreshCompleted();
    }
  }

  void _openExternal() async {
    if (ncObj?.NCInfoPageLink == null) return;
    await launchUrl(
      Uri.parse(ncObj!.NCInfoPageLink!),
      mode: LaunchMode.externalApplication,
    );
  }

  void _favHandler(bool val) async {
    if (ncObj?.NCId == null) return;

    await DatabaseProvider.appDatabase.setNCFav(ncObj!.NCId!, val);
  }

  Widget navigationBuilder(
    int index,
    MainNCTypes scrapperNCType,
    List<ChapterObj> chapObjList,
  ) {
    if (scrapperNCType == MainNCTypes.COMIC) {
      return MangaViewerScreen(
        chapObjList: chapObjList,
        index: index,
        isReversed: false,
      );
    } else {
      return NovelViewerScreen(
        index: index,
        isReversed: false,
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

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
    return Scaffold(
      appBar: AppBar(title: Text(widget.simpleInitData.name)),
      body: RefreshIndicator(
        key: _refreshKey,
        onRefresh: () async {
          await loadData(!firstInit);
          if (firstInit) setState(() => firstInit = false);
        },
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : ValueListenableBuilder(
                valueListenable: selected,
                builder: (context, selectedS, _) {
                  return PopScope<Object?>(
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
                    child: ListView(
                      padding: EdgeInsets.all(10),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Hero(
                                tag: widget.simpleInitData.thumbnail,
                                child: CachedNetworkImage(
                                  fit: BoxFit.cover,
                                  imageUrl:
                                      ncObj?.thumbnail ??
                                      widget.simpleInitData.thumbnail,
                                  width: 120,
                                  height: 160,
                                  progressIndicatorBuilder:
                                      (context, url, progress) =>
                                          CircularProgressIndicator(
                                            value: progress.progress,
                                          ),
                                  errorWidget: (context, url, error) =>
                                      Icon(Icons.error),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ncObj?.title ?? widget.simpleInitData.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  if (ncObj?.author != null)
                                    Row(
                                      children: [
                                        Icon(Icons.person, size: 16),
                                        SizedBox(width: 5),
                                        Expanded(child: Text(ncObj!.author!)),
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
                                        Text(ncObj!.status!.name!),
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
                              .map((tag) => Chip(label: Text(tag.trim())))
                              .toList(),
                        ),
                        SizedBox(height: 10),
                        ExpandableText(
                          text: ncObj?.description ?? "",
                          btnTxtstyle: TextStyle(color: appColors.primary),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              // child: FavBtn(isFav: isFav, onChange: _favHandler),
                              child: Container(
                                // padding: EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: appColors.primary,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                alignment: Alignment.center,
                                child: FavBtn(
                                  isFav: isFav,
                                  onChange: _favHandler,
                                  color: appColors.primaryTxt,
                                ),
                              ),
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
                              onPressed: () {},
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
                        Text('Total: ${chapObjList.length} chapters'),
                        SizedBox(height: 10),
                        //--------------------------------------------------------------------------------------------------------------------
                        ...List.generate(chapObjList.length, (index) {
                          // if (index == 0)
                          //   return Padding(
                          //     padding: const EdgeInsets.all(10),
                          //     child: buildHeader(context),
                          //   );
                          final appColors = Theme.of(
                            context,
                          ).extension<AppThemeExtension>()!.colors;
                          final chapter = chapObjList[index];
                          final dateStr = chapter.releaseDate != null
                              ? DateFormat(
                                  'dd-MM-yy hh:mm a',
                                ).format(chapter.releaseDate!)
                              : "";
                          return ListTile(
                            onLongPress: () {
                              toggleSelection(index, selectedS);
                            },

                            onTap: () {
                              if (selected.value.isEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) {
                                      return navigationBuilder(
                                        index,
                                        chapObjList[0].scrapperNCType,
                                        chapObjList,
                                      );
                                      // if (chapObjList[0].scrapperNCType ==
                                      //     MainNCTypes.COMIC) {
                                      //   return MangaViewerScreen(
                                      //     chapObjList: chapObjList,
                                      //     index: index,
                                      //     isReversed: false,
                                      //   );
                                      // } else {
                                      //   return NovelViewerScreen(
                                      //     index: index,
                                      //     isReversed: false,
                                      //     chapObjList: chapObjList,
                                      //   );
                                      // }
                                    },
                                  ),
                                );
                              } else {
                                toggleSelection(index, selectedS);
                              }
                            },
                            selected: selectedS.contains(index),
                            selectedTileColor: Colors.blue.withOpacity(0.2),
                            leading: chapter.progress > 95
                                ? Icon(Icons.check_circle_outline)
                                : null,
                            title: Text(
                              '${chapter.progress > 2 ? '${chapter.progress}%' : ''}${chapter.chapName}',
                              style: TextStyle(color: appColors.cardTxt),
                            ),
                            subtitle: Text(
                              '${chapter.providerName ?? ''}\n$dateStr',
                              style: TextStyle(color: appColors.cardTxt),
                              textScaler: TextScaler.linear(0.8),
                            ),
                            dense: true,
                            trailing: Icon(
                              Icons.download,
                              color: appColors.cardTxt,
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
