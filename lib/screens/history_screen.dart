import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/info_screen.dart';
import 'package:ak_nc/utils/models/ncAndChapCombined.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  ValueNotifier<List<Ncandchapcombined>> historyList = ValueNotifier([]);

  Future<void> loadHistoryData() async {
    _refreshKey.currentState?.show();
    List<Ncandchapcombined> list =
        (await DatabaseProvider.appDatabase.getNCHistoryList())
            .where((e) => e.ncObj?.lastReadAt != null)
            .toList();

    list.sort((a, b) => b.ncObj!.lastReadAt.compareTo(a.ncObj!.lastReadAt));

    historyList.value = list;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadHistoryData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("History"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () async {
              _refreshKey.currentState?.show();
              await loadHistoryData();
              // Handle press
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadHistoryData,
        key: _refreshKey,
        child: ValueListenableBuilder(
          valueListenable: historyList,
          builder: (context, historyList, _) {
            return ListView(
              children: [
                ...List.generate(historyList.length, (index) {
                  Ncandchapcombined hisObj = historyList[index];
                  var ncObj = hisObj.ncObj;
                  if (ncObj == null) return SizedBox.shrink();
                  String thumbnail = ncObj.thumbnail;
                  return ListTile(
                    onTap: () {
                      // if(!hisObj.ncObj)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InfoScreen(
                            simpleInitData: Scrapper_basic_obj(
                              name: ncObj.title,
                              thumbnail: ncObj.thumbnail,
                              link: ncObj.NCInfoPageLink,
                              scrapperNCType: ncObj.scrapperNCType,
                              scrapperId: ncObj.scrapperId,
                            ),
                            openChapId: ncObj.lastReadChapId,
                          ),
                        ),
                      );
                    },
                    title: Text(
                      hisObj.ncObj?.title ?? "",
                      style: TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 2,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${hisObj.chapterObj?.progress ?? "0"}% - ${DateFormat("dd-MM-yyyy hh:mm a").format(hisObj.ncObj!.lastReadAt)}',
                          style: TextStyle(fontSize: 10),
                          maxLines: 1,
                        ),
                        Text(
                          '${hisObj.ncObj?.scrapperNCType.toString().split(".").last}.${hisObj.ncObj?.scrapperId}',
                          style: TextStyle(fontSize: 10),
                          maxLines: 1,
                        ),

                        Text(
                          hisObj.chapterObj?.chapName ?? "",
                          style: TextStyle(fontSize: 10),
                          maxLines: 1,
                        ),
                      ],
                    ),
                    minTileHeight: 90,
                    leading: SizedBox(
                      width: 60,
                      height: 90,
                      child: AspectRatio(
                        aspectRatio: 0.66,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            httpHeaders: {
                              "Referer":
                                  "${scrappers[ncObj.scrapperNCType]?[ncObj.scrapperId]?.baseUrl}/",
                              "User-Agent":
                                  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                              "Accept":
                                  "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                            },
                            imageUrl: thumbnail,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    // leading: Container(
                    //   height: 90,
                    //   width: 60,
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(8),
                    //     child: CachedNetworkImage(
                    //       imageUrl: thumbnail,
                    //       width: 60,
                    //       height: 90,
                    //       fit: BoxFit.cover, // VERY IMPORTANT
                    //     ),
                    //   ),
                    // ),
                    // leading: CachedNetworkImage(
                    //   imageUrl: thumbnail,
                    // height: 140,
                    // ),
                    // leading: Container(
                    //   width: 100,
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(8),
                    //     child: CachedNetworkImage(
                    //       imageUrl: thumbnail,
                    //       // height: 140,
                    //     ),
                    //   ),
                    // ),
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
