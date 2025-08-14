import 'package:flutter/material.dart';

Future<bool?> showConfirmationDialog({
  required BuildContext context,
  String? title,
  String? subTitle,
  String confirmBtnTxt = "Confirm",
  String cancelBtnTxt = "Cancel",
  String? additionalBtnTxt,
}) {
  return showDialog<bool?>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? "Are you sure?"),
      content: Text(subTitle ?? "Do you really want to proceed?"),
      actions: [
        additionalBtnTxt == null
            ? SizedBox.shrink()
            : ElevatedButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: Text(additionalBtnTxt),
              ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelBtnTxt),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmBtnTxt),
        ),
      ],
    ),
  );
}
