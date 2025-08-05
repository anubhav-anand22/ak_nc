import 'package:flutter/material.dart';

Future<bool?> showConfirmationDialog({
  required BuildContext context,
  String? title,
  String? subTitle,
  String? confirmBtnTxt,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? "Are you sure?"),
      content: Text(subTitle ?? "Do you really want to proceed?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmBtnTxt ?? "Confirm"),
        ),
      ],
    ),
  );
}
