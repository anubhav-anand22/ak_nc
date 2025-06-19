import 'package:flutter/material.dart';

Future<T?> showEnumPicker<T extends Enum>({
    required BuildContext context,
    required String title,
    required List<T> enumValues,
  }) async {
    return await showDialog<T>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: enumValues.map((value) {
              return ListTile(
                title: Text(value.name),
                onTap: () => Navigator.of(context).pop(value),
              );
            }).toList(),
          ),
        );
      },
    );
  }