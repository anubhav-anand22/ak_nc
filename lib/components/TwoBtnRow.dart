
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:flutter/material.dart';

class ButtonRow extends StatelessWidget {
  final String? button1Text;
  final String? button2Text;
  final VoidCallback? onButton1Tap;
  final VoidCallback? onButton2Tap;
  final bool isBtn1Show;
  final bool isBtn2Show;

  const ButtonRow({
    super.key,
    this.button1Text,
    this.button2Text,
    this.onButton1Tap,
    this.onButton2Tap,
    this.isBtn1Show = true,
    this.isBtn2Show = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasBoth = button1Text != null && button2Text != null;
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    List<Widget> buttons = [];

    if (isBtn1Show) {
      buttons.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: hasBoth ? 5 : 0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: appColors.primary,
                foregroundColor: appColors.primaryTxt,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: onButton1Tap,
              child: Text(button1Text!),
            ),
          ),
        ),
      );
    }

    if (isBtn2Show) {
      buttons.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: hasBoth ? 5 : 0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: appColors.primary,
                foregroundColor: appColors.primaryTxt,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: onButton2Tap,
              child: Text(button2Text!),
            ),
          ),
        ),
      );
    }

    return Row(children: buttons);
  }
}
