// import 'dart:typed_data';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_cache_manager/flutter_cache_manager.dart';

// class ProgressiveImage extends StatefulWidget {
//   final String url;
//   final String? referer;
//   final bool cache;
//   final void Function(Uint8List bytes, bool cacheHit)? onData;

//   final double loaderVPadding;
//   final double loaderHPadding;

//   final Key? imgKey;
//   final double scale;
//   final Widget Function(BuildContext, Widget, int?, bool)? frameBuilder;
//   final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
//   final String? semanticLabel;
//   final bool excludeFromSemantics;
//   final double? width;
//   final double? height;
//   final Color? color;
//   final Animation<double>? opacity;
//   final BlendMode? colorBlendMode;
//   final BoxFit? fit;
//   final AlignmentGeometry alignment;
//   final ImageRepeat repeat;
//   final Rect? centerSlice;
//   final bool matchTextDirection;
//   final bool gaplessPlayback;
//   final bool isAntiAlias;
//   final FilterQuality filterQuality;
//   final int? cacheWidth;
//   final int? cacheHeight;

//   const ProgressiveImage({
//     Key? key,
//     required this.url,
//     this.referer,
//     this.cache = true,
//     this.onData,

//     this.loaderVPadding = 100,
//     this.loaderHPadding = 30,

//     this.imgKey,
//     this.scale = 1.0,
//     this.frameBuilder,
//     this.errorBuilder,
//     this.semanticLabel,
//     this.excludeFromSemantics = false,
//     this.width,
//     this.height,
//     this.color,
//     this.opacity,
//     this.colorBlendMode,
//     this.fit,
//     this.alignment = Alignment.center,
//     this.repeat = ImageRepeat.noRepeat,
//     this.centerSlice,
//     this.matchTextDirection = false,
//     this.gaplessPlayback = false,
//     this.isAntiAlias = false,
//     this.filterQuality = FilterQuality.medium,
//     this.cacheWidth,
//     this.cacheHeight,
//   }) : super(key: key);

//   @override
//   _ProgressiveImageState createState() => _ProgressiveImageState();
// }

// class _ProgressiveImageState extends State<ProgressiveImage> {
//   final dio = Dio();
//   final cacheManager = DefaultCacheManager();
//   Uint8List? imageBytes;
//   // double progress = 0.0;
//   ValueNotifier<double> progress = ValueNotifier(0.0);
//   bool isError = false;

//   @override
//   void initState() {
//     super.initState();
//     downloadWithProgress();
//   }

//   @override
//   void dispose() {
//     progress.dispose();
//     super.dispose();
//   }

//   Future<void> downloadWithProgress() async {
//     // Check if file exists in cache
//     if (widget.cache) {
//       final fileInfo = await cacheManager.getFileFromCache(widget.url);
//       if (fileInfo != null) {
//         Uint8List bytes = await fileInfo.file.readAsBytes();
//         imageBytes = bytes;
//         if(!mounted) return;
//         setState(() {
//           isError = false;
//         });
//         if (widget.onData != null) {
//           widget.onData!(bytes, true);
//         }
//         return;
//       }
//     }

//     // Download with progress if not cached
//     final response = await dio.get<Uint8List>(
//       widget.url,
//       options: Options(responseType: ResponseType.bytes),
//       onReceiveProgress: (received, total) {
//         if (total != -1) {
//           progress.value = received / total;
//         }
//       },
//     );

//     Uint8List? data = response.data;

//     if (data == null) {
//       progress.value = 0.0;
//       if(!mounted) return;
//       setState(() {
//         isError = true;
//         imageBytes = null;
//       });
//       return;
//     }

//     // Save to cache
//     await cacheManager.putFile(
//       widget.url,
//       data,
//       fileExtension: 'jpg', // or other extension
//     );

//     imageBytes = data;

//     if(!mounted) return;
//     setState(() {
//       isError = false;
//     });

//     if (widget.onData != null) {
//       widget.onData!(data, true);
//     }

//     return;
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (imageBytes != null) {
//       return Image.memory(
//         imageBytes!,
//         key: widget.imgKey,
//         scale: widget.scale,
//         frameBuilder: widget.frameBuilder,
//         errorBuilder: widget.errorBuilder,
//         semanticLabel: widget.semanticLabel,
//         excludeFromSemantics: widget.excludeFromSemantics,
//         width: widget.width,
//         height: widget.height,
//         color: widget.color,
//         opacity: widget.opacity,
//         colorBlendMode: widget.colorBlendMode,
//         fit: widget.fit,
//         alignment: widget.alignment,
//         repeat: widget.repeat,
//         centerSlice: widget.centerSlice,
//         matchTextDirection: widget.matchTextDirection,
//         gaplessPlayback: widget.gaplessPlayback,
//         isAntiAlias: widget.isAntiAlias,
//         filterQuality: widget.filterQuality,
//         cacheWidth: widget.cacheWidth,
//         cacheHeight: widget.cacheHeight,
//       );
//     }

//     return ValueListenableBuilder(
//       valueListenable: progress,
//       builder: (context, value, _) {
//         return Padding(
//           padding: EdgeInsetsGeometry.symmetric(
//             vertical: widget.loaderVPadding,
//             horizontal: widget.loaderHPadding,
//           ),
//           child: Column(
//             children: [
//               CircularProgressIndicator(value: value),
//               Text('${(value * 100).toStringAsFixed(0)}%'),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ProgressiveImage extends StatefulWidget {
  final String url;
  final String? referer;
  final bool cache;
  final void Function(Uint8List bytes, bool cacheHit)? onData;

  final double loaderVPadding;
  final double loaderHPadding;

  final Key? imgKey;
  final double scale;
  final Widget Function(BuildContext, Widget, int?, bool)? frameBuilder;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final double? width;
  final double? height;
  final Color? color;
  final Animation<double>? opacity;
  final BlendMode? colorBlendMode;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final ImageRepeat repeat;
  final Rect? centerSlice;
  final bool matchTextDirection;
  final bool gaplessPlayback;
  final bool isAntiAlias;
  final FilterQuality filterQuality;
  final int? cacheWidth;
  final int? cacheHeight;

  const ProgressiveImage({
    super.key,
    required this.url,
    this.referer,
    this.cache = true,
    this.onData,
    this.loaderVPadding = 100,
    this.loaderHPadding = 30,
    this.imgKey,
    this.scale = 1.0,
    this.frameBuilder,
    this.errorBuilder,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.width,
    this.height,
    this.color,
    this.opacity,
    this.colorBlendMode,
    this.fit,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.isAntiAlias = false,
    this.filterQuality = FilterQuality.medium,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  State<ProgressiveImage> createState() => _ProgressiveImageState();
}

class _ProgressiveImageState extends State<ProgressiveImage> {
  final ValueNotifier<double> progress = ValueNotifier(0.0);
  final Dio dio = Dio();
  Uint8List? imageBytes;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    _downloadWithProgress();
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  Future<void> _downloadWithProgress() async {
    final cacheManager = DefaultCacheManager();

    if (widget.cache) {
      final fileInfo = await cacheManager.getFileFromCache(widget.url);
      if (fileInfo != null) {
        final bytes = await fileInfo.file.readAsBytes();
        imageBytes = bytes;
        if (!mounted) return;
        setState(() => isError = false);
        widget.onData?.call(bytes, true);
        return;
      }
    }

    try {
      final response = await dio.get<Uint8List>(
        widget.url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: widget.referer != null ? {'referer': widget.referer!} : null,
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            progress.value = received / total;
          }
        },
      );

      final data = response.data;
      if (data == null) throw Exception('No data received');

      if (widget.cache) {
        await cacheManager.putFile(widget.url, data, fileExtension: 'jpg');
      }

      imageBytes = data;
      if (!mounted) return;
      setState(() => isError = false);
      widget.onData?.call(data, false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isError = true;
        imageBytes = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        key: widget.imgKey,
        scale: widget.scale,
        frameBuilder: widget.frameBuilder,
        errorBuilder: widget.errorBuilder,
        semanticLabel: widget.semanticLabel,
        excludeFromSemantics: widget.excludeFromSemantics,
        width: widget.width,
        height: widget.height,
        color: widget.color,
        opacity: widget.opacity,
        colorBlendMode: widget.colorBlendMode,
        fit: widget.fit,
        alignment: widget.alignment,
        repeat: widget.repeat,
        centerSlice: widget.centerSlice,
        matchTextDirection: widget.matchTextDirection,
        gaplessPlayback: widget.gaplessPlayback,
        isAntiAlias: widget.isAntiAlias,
        filterQuality: widget.filterQuality,
        cacheWidth: widget.cacheWidth,
        cacheHeight: widget.cacheHeight,
      );
    }

    if (isError) {
      return const Center(child: Icon(Icons.error_outline));
    }

    return SizedBox(
      height: widget.height ?? 300, // fallback if height is not specified
      width: widget.width ?? double.infinity,
      child: Center(
        child: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (context, value, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(value: value),
                const SizedBox(height: 8),
                Text('${(value * 100).toStringAsFixed(0)}%'),
              ],
            );
          },
        ),
      ),
    );

    //   return Padding(
    //     padding: EdgeInsets.symmetric(
    //       vertical: widget.loaderVPadding,
    //       horizontal: widget.loaderHPadding,
    //     ),
    //     child: ValueListenableBuilder<double>(
    //       valueListenable: progress,
    //       builder: (context, value, _) {
    //         return Column(
    //           mainAxisSize: MainAxisSize.min,
    //           children: [
    //             CircularProgressIndicator(value: value),
    //             const SizedBox(height: 8),
    //             Text('${(value * 100).toStringAsFixed(0)}%'),
    //           ],
    //         );
    //       },
    //     ),
    //   );
  }
}
