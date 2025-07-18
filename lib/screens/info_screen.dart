import 'package:ak_nc/components/FavBtn.dart';
import 'package:ak_nc/components/ProgressiveImage.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/manga_viewer_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperClass/ExpandableText.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/models/scrapper_info_return_obj.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoScreen extends StatefulWidget {
  final Scrapper_basic_obj simpleInitData;

  const InfoScreen({super.key, required this.simpleInitData});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  bool firstInit = true;
  bool isLoading = true;
  bool isDescShow = false;
  // bool isFavNC = false;

  ValueNotifier<bool> isFav = ValueNotifier(true);

  NCObj? ncObj;
  List<ChapterObj> chapObjList = [];
  RefreshController _refreshController = RefreshController();

  Future<void> loadData(bool isLatest) async {
    try {
      ScrapperInfoReturnObj? infoPageData =
          await scrappers[widget.simpleInitData.scrapperNCType]![widget
                  .simpleInitData
                  .scrapperId]
              ?.getInfoPageData(widget.simpleInitData.link, isLatest);

      if (infoPageData == null) return;
      bool isfav = await DatabaseProvider.appDatabase.getIsNCFav(
        infoPageData.ncObj.NCId,
      );
      isFav.value = isfav;
      setState(() {
        isLoading = false;
        ncObj = infoPageData.ncObj;
        chapObjList = infoPageData.chapObjList;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        ncObj = null;
        chapObjList = [];
      });
    } finally {
      _refreshController.refreshCompleted();
    }
  }

  void _openExternal() async {
    String? ncUrl = ncObj?.NCInfoPageLink;
    if (ncUrl == null) return;
    final Uri url = Uri.parse(ncUrl);
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  void _favHandler(bool val) async {
    String? ncId = ncObj?.NCId;
    if (ncId == null) return;
    // setState(() {
    //   isFavNC = !isFavNC;
    // });
    await DatabaseProvider.appDatabase.setNCFav(ncId, val);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        isLoading = true;
        ncObj = null;
        chapObjList = [];
      });
      _refreshController.requestRefresh();
      // print(widget.simpleInitData.link);
      // loadData(false).then((_) {
      //   _refreshController.refreshCompleted();
      // });
    });
  }

  @override
  Widget build(BuildContext context) {
    print(ncObj?.thumbnail);
    AppColors appColors = Theme.of(
      context,
    ).extension<AppThemeExtension>()!.colors;
    return Scaffold(
      appBar: AppBar(title: Text(widget.simpleInitData.name)),
      body: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        onRefresh: () async {
          await loadData(!firstInit);
          if (firstInit) {
            setState(() {
              firstInit = false;
            });
          }
        },
        header: WaterDropHeader(complete: Text("Loading complete")),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ListView(
            physics: BouncingScrollPhysics(),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Hero(
                          tag: widget.simpleInitData.thumbnail,
                          // child: ProgressiveImage(
                          //   url: widget.simpleInitData.thumbnail,
                          //   fit: BoxFit.cover,
                          //   width: 300,
                          //   loaderVPadding: 30,
                          // ),
                          child: CachedNetworkImage(
                            fit: BoxFit.cover,
                            imageUrl: ncObj?.thumbnail ?? widget.simpleInitData.thumbnail,
                            progressIndicatorBuilder:
                                (context, url, downloadProgress) {
                                  return Padding(
                                    padding: EdgeInsetsGeometry.symmetric(
                                      vertical: 20,
                                      horizontal: 20,
                                    ),
                                    child: Column(
                                      children: [
                                        CircularProgressIndicator(
                                          value: downloadProgress.progress,
                                        ),
                                        Text(
                                          '${((downloadProgress.progress ?? 0) * 100).toStringAsFixed(0)}%',
                                        ),
                                      ],
                                    ),
                                  );
                                },
                            errorWidget: (context, url, error) =>
                                Icon(Icons.error),
                          ),
                          // child: Image.network(
                          //   widget.simpleInitData.thumbnail,
                          //   fit: BoxFit.cover,
                          //   width: 300,
                          // ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: constraints.maxWidth - 10,
                              child: Text(
                                ncObj?.title ?? widget.simpleInitData.name,
                                textScaler: TextScaler.linear(1.5),
                                style: TextStyle(fontWeight: FontWeight.bold),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                            if (ncObj?.author != null)
                              Row(
                                children: [
                                  Icon(Icons.person, size: 20),
                                  SizedBox(width: 5),
                                  Container(
                                    width: constraints.maxWidth - 10,
                                    child: Text(
                                      ncObj?.author ?? "",
                                      textScaler: TextScaler.linear(1.1),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                ],
                              ),
                            Row(
                              children: [
                                Icon(Icons.book, size: 20),
                                SizedBox(width: 5),
                                Container(
                                  width: constraints.maxWidth - 16,
                                  child: Text(
                                    '${ncObj?.scrapperNCType.name}.${ncObj?.scrapperId}',
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                ),
                              ],
                            ),
                            if (ncObj?.status?.name != null)
                              Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 5),
                                  Text(ncObj?.status?.name ?? ""),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      (ncObj?.tags?.split(",").map((e) => e.trim()).toList() ??
                              [])
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                child: Container(
                                  padding: EdgeInsets.all(5),
                                  color: appColors.card,
                                  child: Text(
                                    item,
                                    style: TextStyle(color: appColors.cardTxt),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
              SizedBox(height: 10),
              ExpandableText(
                text: ncObj?.description ?? "",
                btnTxtstyle: TextStyle(color: appColors.primary),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 10,
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: appColors.primary, // background color
                        borderRadius: BorderRadius.circular(
                          12,
                        ), // rounded corners
                      ),
                      child: FavBtn(isFav: isFav, onChange: _favHandler),
                      // child: IconButton(
                      //   onPressed: _favHandler,
                      //   // onPressed: () {

                      //   // },
                      //   icon: Icon(
                      //     isFavNC ? Icons.favorite : Icons.favorite_border,
                      //   ),
                      //   // icon: Icon(Icons.favorite),
                      //   tooltip: "Fav",
                      // ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: appColors.primary, // background color
                        borderRadius: BorderRadius.circular(
                          12,
                        ), // rounded corners
                      ),
                      child: IconButton(
                        onPressed: _openExternal,
                        icon: Icon(Icons.public),
                        tooltip: "Web url",
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: appColors.primary, // background color
                        borderRadius: BorderRadius.circular(
                          12,
                        ), // rounded corners
                      ),
                      child: IconButton(
                        onPressed: () => {},
                        icon: Icon(Icons.swap_calls),
                        tooltip: "Migration",
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: appColors.primary, // background color
                        borderRadius: BorderRadius.circular(
                          12,
                        ), // rounded corners
                      ),
                      child: IconButton(
                        onPressed: () => {},
                        icon: Icon(Icons.search),
                        tooltip: "Search",
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text('Total: ${chapObjList.length} chapters'),
              SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: chapObjList.length,
                // reverse: true,
                itemBuilder: (context, index) {
                  DateTime? releaseDate = chapObjList[index].releaseDate;
                  return ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MangaViewerScreen(
                            chapObjList: chapObjList,
                            index: index,
                            isReversed: false,
                          ),
                        ),
                      );
                    },
                    tileColor: Color.fromRGBO(0, 0, 0, 0),
                    contentPadding: EdgeInsetsGeometry.directional(
                      bottom: 10,
                      end: 10,
                      start: 10,
                    ),
                    leading: chapObjList[index].progress > 95
                        ? Icon(Icons.check_circle_outline)
                        : null,
                    trailing: Icon(Icons.download, color: appColors.cardTxt),
                    subtitle: Text(
                      '${chapObjList[index].providerName == null ? "" : '${chapObjList[index].providerName}\n'}${releaseDate == null ? "" : DateFormat('dd-MM-yy hh:mm a').format(releaseDate)}',
                      // '${chapObjList[index].providerName ?? ""}${chapObjList[index].releaseDate != null ? '\n${chapObjList[index].releaseDate}' : ''}',
                      // style: TextStyle(),
                      textScaler: TextScaler.linear(0.8),
                      style: TextStyle(color: appColors.cardTxt),
                    ),
                    title: Text(
                      '${chapObjList[index].progress > 2 ? '${chapObjList[index].progress}%' : ''}${chapObjList[index].chapName}',
                      style: TextStyle(color: appColors.cardTxt),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      // body: SmartRefresher(
      //   controller: _refreshController,
      //   enablePullDown: true,
      //   onRefresh: () async {
      //     await loadData(!firstInit);
      //     if (firstInit) {
      //       setState(() {
      //         firstInit = false;
      //       });
      //     }
      //   },
      //   header: WaterDropHeader(complete: Text("Loading complete")),
      //   child: Padding(
      //     padding: const EdgeInsets.all(10.0),

      //     child: ListView(
      //       // crossAxisAlignment: CrossAxisAlignment.start,
      //       // spacing: 10,
      //       physics: BouncingScrollPhysics(),
      //       children: [
      //         Row(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Expanded(
      //               flex: 4,
      //               child: Padding(
      //                 padding: const EdgeInsets.only(right: 10),
      //                 child: ClipRRect(
      //                   borderRadius: BorderRadius.circular(10),
      //                   child: Hero(
      //                     tag: widget.simpleInitData.thumbnail,
      //                     child: Image.network(
      //                       widget.simpleInitData.thumbnail,
      //                       fit: BoxFit.cover,
      //                       width: 300,
      //                     ),
      //                   ),
      //                 ),
      //               ),
      //             ),
      //             Expanded(
      //               flex: 6,
      //               child: Column(
      //                 crossAxisAlignment: CrossAxisAlignment.start,
      //                 children: [
      //                   Text(
      //                     ncObj?.title ?? widget.simpleInitData.name,
      //                     textScaler: TextScaler.linear(1.5),
      //                     style: TextStyle(fontWeight: FontWeight.bold),
      //                   ),
      //                   ncObj?.author != null
      //                       ? Row(
      //                           children: [
      //                             Icon(Icons.person, size: 20),
      //                             SizedBox(width: 5),
      //                             Text(
      //                               ncObj?.author ?? "",
      //                               textScaler: TextScaler.linear(1.1),
      //                               style: TextStyle(
      //                                 fontWeight: FontWeight.bold,
      //                               ),
      //                             ),
      //                           ],
      //                         )
      //                       : SizedBox.shrink(),
      //                   Row(
      //                     children: [
      //                       Icon(Icons.book, size: 20),
      //                       SizedBox(width: 5),
      //                       Text(
      //                         '${ncObj?.scrapperNCType.name}.${ncObj?.scrapperId}',
      //                       ),
      //                     ],
      //                   ),

      //                   ncObj?.status?.name != null
      //                       ? Row(
      //                           children: [
      //                             Icon(Icons.edit, size: 20),
      //                             SizedBox(width: 5),
      //                             Text(ncObj?.status?.name ?? ""),
      //                           ],
      //                         )
      //                       : SizedBox.shrink(),
      //                 ],
      //               ),
      //             ),
      //           ],
      //         ),
      //         SingleChildScrollView(
      //           scrollDirection: Axis.horizontal,
      //           // padding: EdgeInsets.symmetric(horizontal: 12),
      //           child: Row(
      //             spacing: 10,
      //             children:
      //                 (ncObj?.tags?.split(",").map((e) => e.trim()).toList() ??
      //                         [])
      //                     .map(
      //                       (item) => ClipRRect(
      //                         borderRadius: BorderRadius.all(
      //                           Radius.circular(10),
      //                         ),
      //                         child: Container(
      //                           padding: EdgeInsets.all(5),
      //                           color:
      //                               appColors.card, // move backgroundColor here
      //                           child: Text(
      //                             item,
      //                             style: TextStyle(color: appColors.cardTxt),
      //                           ),
      //                         ),
      //                       ),
      //                     )
      //                     .toList(),
      //           ),
      //         ),
      //         ExpandableText(
      //           text: ncObj?.description ?? "",
      //           btnTxtstyle: TextStyle(color: appColors.primary),
      //         ),
      //         Text('Total: ${chapObjList.length} chapters'),
      //         Flexible(
      //           child: ListView.builder(
      //             itemCount: chapObjList.length,
      //             scrollDirection: Axis.horizontal,
      //             itemBuilder: (context, index) {
      //               return ListTile(
      //                 leading: Icon(Icons.fastfood),
      //                 title: Text(chapObjList[index].chapName),
      //               );
      //             },
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      // ),
    );
  }
}
