import 'package:ak_nc/utils/const/disclaimer.dart';
import 'package:flutter/material.dart';

Future<bool?> showInitialDisclaimer(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("Disclaimer!"),
      content: Text(disclaimer),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text("Close app"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text("OK"),
        ),
      ],
    ),
  );
}
