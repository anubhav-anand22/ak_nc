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
  const NCMainItem({super.key, required this.ncObj});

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
                ),
                //SubText
                Text(
                  widget.ncObj.scrapperId.trim(),
                  style: TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          Positioned(
            top: 5,
            left: 5,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: appColors.primary, // background color
                borderRadius: BorderRadius.circular(4), // rounded corners
              ),
              child: Text(
                widget.ncObj.scrapperNCType == MainNCTypes.COMIC ? "C" : "N",
                style: TextStyle(color: appColors.primaryTxt),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
