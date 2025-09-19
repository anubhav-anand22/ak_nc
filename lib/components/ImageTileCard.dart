import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImageTitleCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final String referer;

  const ImageTitleCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.width = 150,
    this.height = 250,
    this.onTap,
    required this.referer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior:
          Clip.antiAlias, // This ensures the image corners are clipped
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: height,
          child: Column(
            children: [
              Expanded(
                flex: 8, // 90%
                child: Hero(
                  tag: imageUrl,
                  child: CachedNetworkImage(
                    httpHeaders: {
                      "Referer": referer,
                      "User-Agent":
                          "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                      "Accept":
                          "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                    },
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    progressIndicatorBuilder: (context, url, downloadProgress) {
                      return Padding(
                        padding: EdgeInsetsGeometry.symmetric(
                          vertical: 100,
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
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
                  // child: Image.network(
                  //   imageUrl,
                  //   fit: BoxFit.cover,
                  //   width: double.infinity,
                  // ),
                ),
              ),
              Expanded(
                flex: 3, // 10%
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  // child: Container(
                  //   color: Colors.white,
                  //   alignment: Alignment.center,
                  //   child: ,
                  // ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
