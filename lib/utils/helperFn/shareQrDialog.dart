import 'dart:math';

import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/utils/helperFn/checkForUpdate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:qr_flutter/qr_flutter.dart';

void shareQrDialog(AppColors appColors, BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => ShareQr(appColors: appColors),
  );
}

class ShareQr extends StatefulWidget {
  final AppColors appColors;
  const ShareQr({super.key, required this.appColors});

  @override
  State<ShareQr> createState() => _ShareQrState();
}

class _ShareQrState extends State<ShareQr> {
  String? url;

  void loadUrl() async {
    final (String? newAppVersion, String? apkUrl) =
        await getNewAppVersionAndUrl();

    if (apkUrl == null) return;
    setState(() {
      url = apkUrl;
    });
  }

  @override
  void initState() {
    loadUrl();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final size =
        (min(
          MediaQuery.of(context).size.width,
          MediaQuery.of(context).size.height,
        ) *
        (3 / 4));

    if (url == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: widget.appColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CircularProgressIndicator(color: widget.appColors.txt),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: QrImageView(
            data: url!,
            version: QrVersions.auto,
            size: size - 20,
            gapless: true,
            backgroundColor: widget.appColors.bg,
            dataModuleStyle: QrDataModuleStyle(color: widget.appColors.txt, dataModuleShape: QrDataModuleShape.square),
            eyeStyle: QrEyeStyle(color: widget.appColors.txt, eyeShape: QrEyeShape.square),
          ),
        ),
        SizedBox(height: 10),
        Container(
          width: size + 20,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: widget.appColors.bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(url!),
        ),
        SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url!));
            Fluttertoast.showToast(msg: "Copied app url to clipboard");
          },
          child: Icon(Icons.copy, color: widget.appColors.txt),
        ),
      ],
    );
  }
}
