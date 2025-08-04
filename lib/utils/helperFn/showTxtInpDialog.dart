import 'package:flutter/material.dart';

Future<String?> showTxtInpDialog({
  required BuildContext context,
  String title = "",
  String? hint,
  String? okBtnTxt,
}) {
  TextEditingController controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint ?? "Text input"),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(), // Cancel
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text), // OK
            child: Text(okBtnTxt ?? 'OK'),
          ),
        ],
      );
    },
  );

  // return showDialog<bool>(
  //   context: context,
  //   builder: (context) {
  //     String txt = "";
  //     return AlertDialog(
  //     title: Text(title ?? "Are you sure?"),
  //     content: Text(subTitle ?? "Do you really want to proceed?"),

  //     actions: [
  //       TextButton(
  //         onPressed: () => Navigator.of(context).pop(false),
  //         child: Text("Cancel"),
  //       ),
  //       ElevatedButton(
  //         onPressed: () => Navigator.of(context).pop(true),
  //         child: Text("Confirm"),
  //       ),
  //     ],
  //   )
  //   }
  // );
}
