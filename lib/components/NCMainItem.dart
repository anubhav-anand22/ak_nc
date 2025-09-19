import 'package:ak_nc/screens/info_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class NCMainItem extends StatelessWidget {
  final NCObj ncObj;
  final int? totalChaps;
  final int? totalDownloadedChaps;
  final int? yetToReadChapNum;
  final double? screenWidth;
  final double minHeight;

  const NCMainItem({
    super.key,
    required this.ncObj,
    this.totalChaps,
    this.totalDownloadedChaps,
    this.yetToReadChapNum,
    this.screenWidth,
    required this.minHeight,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    return GestureDetector(
      onTap: () {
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
            ),
          ),
        );
      },
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  httpHeaders: {
                    "Referer": "${scrappers[ncObj.scrapperNCType]?[ncObj.scrapperId]?.baseUrl}/",
                    "User-Agent":
                        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                    "Accept":
                        "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                  },
                  imageUrl: ncObj.thumbnail,
                  width: double.infinity,
                  // height: minHeight, // fixed height
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: minHeight,
                    width: double.infinity,
                    color: Colors.grey[200],
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ncObj.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                ncObj.author ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10),
              ),
              Text(
                ncObj.scrapperId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
          Positioned(
            top: 5,
            left: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(
                  label: ncObj.scrapperNCType == MainNCTypes.COMIC
                      ? "COMIC"
                      : "NOVEL",
                  appColors: appColors,
                ),
                if ((totalChaps ?? 0) > 0) ...[
                  const SizedBox(height: 3),
                  _label(
                    label: 'C:$totalChaps',
                    appColors: appColors,
                    fontSize: 8,
                  ),
                ],
                if ((totalDownloadedChaps ?? 0) > 0) ...[
                  const SizedBox(height: 3),
                  _label(
                    label: 'D:$totalDownloadedChaps',
                    appColors: appColors,
                    fontSize: 8,
                  ),
                ],
                if ((yetToReadChapNum ?? 0) > 0) ...[
                  const SizedBox(height: 3),
                  _label(
                    label: 'R:$yetToReadChapNum',
                    appColors: appColors,
                    fontSize: 8,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label({
    required String label,
    required AppColors appColors,
    double fontSize = 10,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: appColors.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(color: appColors.primaryTxt, fontSize: fontSize),
      ),
    );
  }
}

// import 'package:ak_nc/components/ImageTileCard.dart';
// import 'package:ak_nc/screens/info_screen.dart';
// import 'package:ak_nc/theme/app_theme_extension.dart';
// import 'package:ak_nc/utils/enum/MainNCTypes.dart';
// import 'package:ak_nc/utils/models/nc_obj.dart';
// import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';

// class NCMainItem extends StatefulWidget {
//   final NCObj ncObj;
//   final int? totalChaps;
//   final int? totalDownloadedChaps;
//   final double? screenWidth;
//   final double minHeight;

//   const NCMainItem({
//     super.key,
//     required this.ncObj,
//     this.totalChaps,
//     this.totalDownloadedChaps,
//     this.screenWidth,
//     required this.minHeight,
//   });

//   @override
//   State<NCMainItem> createState() => _NCMainItemState();
// }

// class _NCMainItemState extends State<NCMainItem> {
//   @override
//   Widget build(BuildContext context) {
//     final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => InfoScreen(
//               simpleInitData: Scrapper_basic_obj(
//                 name: widget.ncObj.title,
//                 thumbnail: widget.ncObj.thumbnail,
//                 link: widget.ncObj.NCInfoPageLink,
//                 scrapperNCType: widget.ncObj.scrapperNCType,
//                 scrapperId: widget.ncObj.scrapperId,
//               ),
//             ),
//           ),
//         );
//       },
//       child: Stack(
//         children: [
//           Container(
//             // width: 100,
//             width: double.infinity,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(8),
//                   child: ConstrainedBox(
//                     constraints: BoxConstraints(
//                       minHeight:
//                           widget.minHeight, // Set your desired minimum height
//                     ),
//                     child: CachedNetworkImage(
//                       imageUrl: widget.ncObj.thumbnail,
//                       width: double.infinity,
//                       placeholder: (context, url) => Center(
//                         child: CircularProgressIndicator(
//                           color: appColors.primary,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 Text(
//                   widget.ncObj.title,
//                   maxLines: 2,
//                   style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
//                   // textAlign: TextAlign.justify,
//                   softWrap: true,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 //SubText
//                 Text(
//                   widget.ncObj.author ?? "",
//                   style: TextStyle(fontSize: 10),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 Text(
//                   widget.ncObj.scrapperId,
//                   style: TextStyle(fontSize: 10),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//           Positioned(
//             top: 5,
//             left: 5,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
//                   decoration: BoxDecoration(
//                     color: appColors.primary,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(
//                         widget.ncObj.scrapperNCType == MainNCTypes.COMIC
//                             ? "COMIC"
//                             : "NOVEL",
//                         style: TextStyle(
//                           color: appColors.primaryTxt,
//                           fontSize: 10,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 3),
//                 (widget.totalChaps ?? 0) > 0
//                     ? Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 4,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: appColors.primary,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Row(
//                           children: [
//                             Text(
//                               'C:${widget.totalChaps.toString()}',
//                               style: TextStyle(
//                                 color: appColors.primaryTxt,
//                                 fontSize: 10,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : SizedBox.shrink(),
//                 SizedBox(height: 3),
//                 (widget.totalDownloadedChaps ?? 0) > 0
//                     ? Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 4,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: appColors.primary,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Row(
//                           children: [
//                             Text(
//                               'D:${widget.totalDownloadedChaps.toString()}',
//                               style: TextStyle(
//                                 color: appColors.primaryTxt,
//                                 fontSize: 10,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : SizedBox.shrink(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
