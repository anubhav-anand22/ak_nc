import 'dart:convert';

import 'package:ak_nc/components/NCMainItem.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/models/nc_sort_and_filter.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/nc_obj_chap-num_download-num.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/scrappers/manga/manga_park/main.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ValueNotifier<List<NCObjChapNumDownloadNum>> ncList = ValueNotifier([]);
  ValueNotifier<NCSortAndFilter> sortAndFilter = ValueNotifier(
    NCSortAndFilter(sortBy: "Name"),
  );
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  Future<void> loadInitData() async {
    ncList.value = (await DatabaseProvider.appDatabase
        .getNCListWithChapAndDownloadNum());
    final prefs = await SharedPreferences.getInstance();
    String? sortAndFilterStoredData = prefs.getString("sort_and_filter");
    if (sortAndFilterStoredData != null) {
      final Map<String, dynamic> jsonData = jsonDecode(sortAndFilterStoredData);
      sortAndFilter.value = NCSortAndFilter.fromJson(jsonData);
    }
    sortAndFilterHandler(init: true);
  }

  void sortAndFilterHandler({bool init = false}) async {
    List<NCObjChapNumDownloadNum> list = [...ncList.value];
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      _refreshKey.currentState?.show();
      loadInitData();
      reactToSortAndFilter();
    });
  }

  @override
  void dispose() {
    sortAndFilter.removeListener(sortAndFilterHandler);
    super.dispose();
  }

  Future<void> _triggerRefresh() async {
    await loadInitData();
  }

  void openSort() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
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
    int columns = 3;
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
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
            return GridView.count(
              crossAxisCount: columns,
              childAspectRatio: 0.47,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              padding: EdgeInsets.all(10),
              children: [
                ...List.generate(ncList.length, (index) {
                  print(ncList[index].ncObj.title);
                  // return Text(ncList.value[index].title);
                  return NCMainItem(
                    ncObj: ncList[index].ncObj,
                    totalChaps: ncList[index].chapNum,
                    totalDownloadedChaps: ncList[index].downloadChapNum,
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
