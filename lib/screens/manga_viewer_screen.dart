import 'package:ak_nc/components/ProgressiveImage.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/models/chapter_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  final ValueNotifier<List<String>?> mangaImgList = ValueNotifier([]);
  final ValueNotifier<bool> isFetchingListData = ValueNotifier(true);

  void loadUrlList() async {
    try {
      isFetchingListData.value = true;
      ChapterObj chapterObj = widget.chapObjList[widget.index];
      List<String>? imgList =
          await scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId]!
              .getImageUrls(chapterObj.chapUrl);

      if (imgList == null) {
        mangaImgList.value = null;
        return;
      }

      mangaImgList.value = imgList;
    } catch (e) {
      print(e);
    } finally {
      isFetchingListData.value = false;
    }
  }

  void showBottomSheet(String url) {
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
                onTap: () {
                  print("not implemented");
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    // Enter full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    loadUrlList();
  }

  @override
  void dispose() {
    // Exit full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ChapterObj chapterObj = widget.chapObjList[widget.index];
    Scrapper? scr =
        scrappers[chapterObj.scrapperNCType]![chapterObj.scrapperId];
    String referer = "${scr?.baseUrl}/" ?? "https://google.com/";
    return Scaffold(
      // appBar: AppBar(title: Text(widget.chapObjList[widget.index].chapName)),
      body: LayoutBuilder(
        builder: (context, container) {
          // return ListView(
          //   children: [
          //     ValueListenableBuilder(
          //       valueListenable: isFetchingListData,
          //       builder: (isFetchingListDataCtx, isFetchingListDataValue, _) {
          //         if (isFetchingListDataValue) {
          //           return Container(
          //             width: container.maxWidth,
          //             height: container.maxWidth,
          //             child: Padding(
          //               padding: EdgeInsetsGeometry.all(20),
          //               child: Column(
          //                 children: [
          //                   CircularProgressIndicator(),
          //                   Text('Loading image list'),
          //                 ],
          //               ),
          //             ),
          //           );
          //         }
          //         return ValueListenableBuilder(
          //           valueListenable: mangaImgList,
          //           builder: (context, value, _) {
          //             if (value == null) {
          //               return Text("Unable to fetch image list");
          //             }
          //             return ListView.builder(
          //               shrinkWrap: true,
          //               physics: BouncingScrollPhysics(),
          //               itemCount: value.length,
          //               itemBuilder: (context, index) {
          //                 return AspectRatioImage(
          //                   url: value[index],
          //                   referer: referer,
          //                   onTap: showBottomSheet,
          //                 );
          //               },
          //             );
          //           },
          //         );
          //       },
          //     ),
          //   ],
          // );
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
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: BouncingScrollPhysics(),
                    itemCount: value.length,
                    itemBuilder: (context, index) {
                      return AspectRatioImage(
                        url: value[index],
                        referer: referer,
                        onTap: showBottomSheet,
                      );
                    },
                  );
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
  final Function(String url) onTap;

  const AspectRatioImage({
    required this.url,
    required this.referer,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            onTap(url);
          },
          child: CachedNetworkImage(
            imageUrl: url,
            httpHeaders: {"Referer": referer},
            progressIndicatorBuilder: (context, url, downloadProgress) {
              return Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  vertical: 100,
                  horizontal: 20,
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(value: downloadProgress.progress),
                    Text(
                      '${((downloadProgress.progress ?? 0) * 100).toStringAsFixed(0)}%',
                    ),
                  ],
                ),
              );
            },
            errorWidget: (context, url, error) => Icon(Icons.error),
          ),
          // child: ProgressiveImage(
          //   url: url,
          //   referer: referer, // optional
          //   cache: true,
          // ),
          // child: Image.network(
          //   url,
          //   headers: {
          //     "User-Agent":
          //         'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
          //     "Referer": referer,
          //   },
          //   width: constraints.maxWidth, // screen width
          //   fit: BoxFit.fitWidth,
          //   loadingBuilder: (context, child, loadingProgress) {
          //     if (loadingProgress == null) return child;

          //     final expected = loadingProgress.expectedTotalBytes ?? 1;
          //     final loaded = loadingProgress.cumulativeBytesLoaded;

          //     final progress = loaded / expected;

          //     return Padding(
          //       padding: EdgeInsetsGeometry.symmetric(
          //         vertical: 100,
          //         horizontal: 20,
          //       ),
          //       child: Column(
          //         children: [
          //           CircularProgressIndicator(value: progress),
          //           Text('${(progress * 100).toStringAsFixed(0)}%'),
          //         ],
          //       ),
          //     );
          //   },
          // ),
        );
      },
    );
  }
}
