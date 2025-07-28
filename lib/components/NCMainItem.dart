import 'package:ak_nc/components/ImageTileCard.dart';
import 'package:ak_nc/screens/info_screen.dart';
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
    // return ImageTitleCard(
    //   imageUrl: widget.ncObj.thumbnail,
    //   title: widget.ncObj.title,
    // );
    // return Column(
    //   children: [
    //     CachedNetworkImage(
    //       imageUrl: widget.ncObj.thumbnail,
    //       width: double.infinity,
    //     ),
    //     Text(widget.ncObj.title),
    //     Text(
    //       '${widget.ncObj.scrapperNCType.toString()}.${widget.ncObj.scrapperId}',
    //     ),
    //   ],
    // );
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
      child: Container(
        width: double.infinity,

        child: Column(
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
              style: TextStyle(fontSize: 15),
            ),
            Text(
              widget.ncObj.scrapperId.trim(),
              maxLines: 1,
              style: TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
