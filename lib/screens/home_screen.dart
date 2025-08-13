import 'dart:convert';

import 'package:ak_nc/components/NCMainItem.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/main.dart';
import 'package:ak_nc/screens/explore_screen.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/models/nc_sort_and_filter.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/nc_obj_chap-num_download-num.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/scrappers/manga/manga_park/main.dart';

class HomeScreen extends StatefulWidget {
  final ValueNotifier<int> homeBtnClickCountOnFocus;

  const HomeScreen({super.key, required this.homeBtnClickCountOnFocus});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  List<NCObjChapNumDownloadNum> ncListPerma = [];
  String appVersion = "";

  ValueNotifier<List<NCObjChapNumDownloadNum>> ncList = ValueNotifier([]);
  ValueNotifier<NCSortAndFilter> sortAndFilter = ValueNotifier(
    NCSortAndFilter(sortBy: "Name"),
  );
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  Future<void> loadInitData() async {
    final info = await PackageInfo.fromPlatform();

    setState(() {
      appVersion = info.version;
    });
    ncListPerma = (await DatabaseProvider.appDatabase
        .getNCListWithChapAndDownloadNum(isOnlyFav: true));
    ncList.value = [...ncListPerma];
    final prefs = await SharedPreferences.getInstance();
    String? sortAndFilterStoredData = prefs.getString("sort_and_filter");
    if (sortAndFilterStoredData != null) {
      final Map<String, dynamic> jsonData = jsonDecode(sortAndFilterStoredData);
      sortAndFilter.value = NCSortAndFilter.fromJson(jsonData);
    }
    sortAndFilterHandler(init: true);
  }

  void sortAndFilterHandler({bool init = false}) async {
    // List<NCObjChapNumDownloadNum> list = [...ncList.value];
    List<NCObjChapNumDownloadNum> list = [...ncListPerma];
    list.sort((a, b) {
      switch (sortAndFilter.value.sortBy) {
        case "Name":
          return a.ncObj.title.compareTo(b.ncObj.title);
        case 'Chapters':
          return a.chapNum.compareTo(b.chapNum);
        case 'Download':
          return a.downloadChapNum.compareTo(b.downloadChapNum);
        case 'Added':
          return a.ncObj.createdAt.compareTo(b.ncObj.createdAt);
        case 'Updated':
          return a.ncObj.updatedAt.compareTo(b.ncObj.updatedAt);
        case 'Last read':
          return a.ncObj.lastReadAt.compareTo(b.ncObj.lastReadAt);
        case 'Author':
          return a.ncObj.author?.compareTo(b.ncObj.author ?? "") ?? -1;
        default:
          return 1;
      }
    });

    if (!sortAndFilter.value.showComic) {
      // List<String> l = [...hiddenList.value];
      // for (var i in list) {
      //   if (i.ncObj.scrapperNCType == MainNCTypes.COMIC) {
      //     l.add(i.ncObj.NCId);
      //   }
      // }
      // hiddenList.value = l;
      list = ncListPerma
          .where((e) => e.ncObj.scrapperNCType != MainNCTypes.COMIC)
          .toList();
    }
    if (!sortAndFilter.value.showNovel) {
      // List<String> l = [...hiddenList.value];
      // for (var i in list) {
      //   if (i.ncObj.scrapperNCType == MainNCTypes.NOVEL) {
      //     l.add(i.ncObj.NCId);
      //   }
      // }
      // hiddenList.value = l;
      list = ncListPerma
          .where((e) => e.ncObj.scrapperNCType != MainNCTypes.NOVEL)
          .toList();
    }
    print(list.length);

    if (sortAndFilter.value.sortOrderAce) {
      ncList.value = list;
    } else {
      ncList.value = list.reversed.toList();
    }

    if (!init) setSortAndFilterPreferenceData();
  }

  void setSortAndFilterPreferenceData() async {
    String sortAndFilterJsonStr = jsonEncode(sortAndFilter.value.toJson());
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("sort_and_filter", sortAndFilterJsonStr);
  }

  void reactToSortAndFilter() {
    sortAndFilter.addListener(sortAndFilterHandler);
  }

  void onHomeBtnClickCountOnFocus() {
    // print("onHomeBtnClickCountOnFocus");
    openSort();
  }

  void onScreenFocus() {
    _refreshKey.currentState?.show();
    _triggerRefresh();
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   routeObserver.subscribe(this, ModalRoute.of(context)!);
  // }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      _refreshKey.currentState?.show();
      loadInitData();
      reactToSortAndFilter();
      widget.homeBtnClickCountOnFocus.addListener(onHomeBtnClickCountOnFocus);
      final route = ModalRoute.of(context);
      if (route is PageRoute) {
        routeObserver.subscribe(this, route);
      }
      bottomNavigationCurrentIndex.addListener(() {
        if (bottomNavigationCurrentIndex.value == 0) {
          Future.delayed(Duration(microseconds: 500)).then((dynamic _) {
            onScreenFocus();
          });
        }
      });
    });
  }

  @override
  void dispose() {
    sortAndFilter.removeListener(sortAndFilterHandler);
    widget.homeBtnClickCountOnFocus.removeListener(onHomeBtnClickCountOnFocus);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() {
    print("Screen was pushed");
  }

  @override
  void didPopNext() {
    print("Returned to this screen");
  }

  @override
  void didPushNext() {
    print("Navigated away from this screen");
  }

  @override
  void didPop() {
    print("This screen was popped");
  }

  Future<void> _triggerRefresh() async {
    await loadInitData();
  }

  void openSort() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        final appColors = Theme.of(
          context,
        ).extension<AppThemeExtension>()!.colors;
        return Container(
          padding: EdgeInsets.all(16),
          height: 300,
          width: double.infinity,
          child: ValueListenableBuilder(
            valueListenable: sortAndFilter,
            builder: (context, sortAndFilterR, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Column no.",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: sortAndFilterR.columnNum,
                          borderRadius: BorderRadius.circular(10),
                          items: [1, 2, 3, 4].map((int value) {
                            return DropdownMenuItem<int>(
                              value: value,
                              child: Text(value.toString()),
                            );
                          }).toList(),
                          onChanged: (int? newValue) {
                            if (newValue != null) {
                              sortAndFilter.value = sortAndFilter.value
                                  .copyWith(columnNum: newValue);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        "Sort by",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton(
                          isExpanded: true,
                          value: sortAndFilterR.sortBy,
                          borderRadius: BorderRadius.circular(10),
                          items:
                              [
                                'Name',
                                'Chapters',
                                'Download',
                                "Added",
                                "Updated",
                                "Last read",
                                "Author",
                              ].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              sortAndFilter.value = sortAndFilter.value
                                  .copyWith(sortBy: newValue);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        "Order",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton(
                          isExpanded: true,
                          value: sortAndFilterR.sortOrderAce ? "ASC" : "DES",
                          borderRadius: BorderRadius.circular(10),
                          items: [
                            DropdownMenuItem<String>(
                              value: "ASC",
                              child: Text("Ascending"),
                            ),
                            DropdownMenuItem<String>(
                              value: "DES",
                              child: Text("Descending"),
                            ),
                          ],
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              sortAndFilter.value = sortAndFilter.value
                                  .copyWith(sortOrderAce: newValue == "ASC");
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Comic",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Checkbox(
                        activeColor: appColors.primary,
                        value: sortAndFilterR.showComic,
                        onChanged: (bool? val) {
                          if (val != null) {
                            sortAndFilter.value = sortAndFilter.value.copyWith(
                              showComic: val,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Novel",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Checkbox(
                        activeColor: appColors.primary,
                        value: sortAndFilterR.showNovel,
                        onChanged: (bool? val) {
                          if (val != null) {
                            sortAndFilter.value = sortAndFilter.value.copyWith(
                              showNovel: val,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // int columns = 3;
    double screenWidth = MediaQuery.of(context).size.width;
    double minHeight = ((screenWidth / 3) * 1.497) - 50;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Home'),
            SizedBox(width: 4),
            Text(appVersion, style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.sort), onPressed: openSort),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _refreshKey.currentState?.show();
              _triggerRefresh();
              // Handle press
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        key: _refreshKey,
        onRefresh: _triggerRefresh,
        child: ValueListenableBuilder(
          valueListenable: ncList,
          builder: (context, ncList, _) {
            if (ncList.isEmpty) {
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
                    Text("Library is empty"),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ExploreScreen()),
                        );
                      },
                      child: Text("Explore"),
                    ),
                    //                     Text('''

                    // ''', textAlign: TextAlign.center),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: AlignedGridView.count(
                crossAxisCount: sortAndFilter
                    .value
                    .columnNum, // Items per row (like Wrap auto-wrapping)
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                itemCount: ncList.length,
                addAutomaticKeepAlives: true,
                itemBuilder: (context, index) {
                  return NCMainItem(
                    ncObj: ncList[index].ncObj,
                    totalChaps: ncList[index].chapNum,
                    totalDownloadedChaps: ncList[index].downloadChapNum,
                    yetToReadChapNum: ncList[index].yetToReadChapNum,
                    minHeight: minHeight,
                  );
                },
              ),
            );
            // return GridView.builder(
            //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            //     crossAxisCount: columns,
            //     // childAspectRatio: 0.42,
            //     mainAxisSpacing: 10,
            //     crossAxisSpacing: 10,
            //   ),
            //   shrinkWrap: true,

            //   padding: EdgeInsets.all(10),
            //   itemCount: ncList.length,
            //   itemBuilder: (ctx, index) {
            //     return NCMainItem(
            //       ncObj: ncList[index].ncObj,
            //       totalChaps: ncList[index].chapNum,
            //       totalDownloadedChaps: ncList[index].downloadChapNum,
            //       minHeight: minHeight,
            //     );
            //   },
            // );
            // return GridView.count(
            //   crossAxisCount: columns,
            //   childAspectRatio: 0.47,
            //   mainAxisSpacing: 10,
            //   crossAxisSpacing: 10,
            //   padding: EdgeInsets.all(10),
            //   children: [
            //     ...List.generate(ncList.length, (index) {
            //       print(ncList[index].ncObj.title);
            //       // return Text(ncList.value[index].title);
            //       return NCMainItem(
            //         ncObj: ncList[index].ncObj,
            //         totalChaps: ncList[index].chapNum,
            //         totalDownloadedChaps: ncList[index].downloadChapNum,
            //         minHeight: minHeight,
            //       );
            //     }),
            //   ],
            // );
          },
        ),
      ),
    );
  }
}
