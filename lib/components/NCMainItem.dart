import 'package:ak_nc/components/ImageTileCard.dart';
import 'package:ak_nc/screens/info_screen.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/enum/MainNCTypes.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class NCMainItem extends StatefulWidget {
  final NCObj ncObj;
  final int? totalChaps;
  final int? totalDownloadedChaps;

  const NCMainItem({
    super.key,
    required this.ncObj,
    this.totalChaps,
    this.totalDownloadedChaps,
  });

  @override
  State<NCMainItem> createState() => _NCMainItemState();
}

class _NCMainItemState extends State<NCMainItem> {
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
                name: widget.ncObj.title,
                thumbnail: widget.ncObj.thumbnail,
                link: widget.ncObj.NCInfoPageLink,
                scrapperNCType: widget.ncObj.scrapperNCType,
                scrapperId: widget.ncObj.scrapperId,
              ),
            ),
          ),
        );
      },
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: widget.ncObj.thumbnail,
                    width: double.infinity,
                  ),
                ),
                Text(
                  widget.ncObj.title,
                  maxLines: 2,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  // textAlign: TextAlign.justify,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                ),
                //SubText
                Text(
                  widget.ncObj.author ?? "",
                  style: TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.ncObj.scrapperId,
                  style: TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Positioned(
            top: 5,
            left: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: appColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Text(
                        widget.ncObj.scrapperNCType == MainNCTypes.COMIC
                            ? "COMIC"
                            : "NOVEL",
                        style: TextStyle(
                          color: appColors.primaryTxt,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 3),
                (widget.totalChaps ?? 0) > 0
                    ? Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'C:${widget.totalChaps.toString()}',
                              style: TextStyle(
                                color: appColors.primaryTxt,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SizedBox.shrink(),
                SizedBox(height: 3),
                (widget.totalDownloadedChaps ?? 0) > 0
                    ? Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'D:${widget.totalDownloadedChaps.toString()}',
                              style: TextStyle(
                                color: appColors.primaryTxt,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
