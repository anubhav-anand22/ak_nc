import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:flutter/material.dart';

class FavBtn extends StatefulWidget {
  final ValueNotifier<bool> isFav;
  final ValueChanged<bool> onChange;
  final Color? color;

  const FavBtn({
    super.key,
    required this.isFav,
    required this.onChange,
    this.color,
  });

  @override
  State<FavBtn> createState() => _FavBtnState();
}

class _FavBtnState extends State<FavBtn> {
  void _onPressed() async {
    bool newVal = !widget.isFav.value;

    if (newVal == false) {
      final confirmed = await showConfirmationDialog(context: context);

      print(confirmed);

      if (confirmed == false) return;
    }

    widget.isFav.value = newVal;
    widget.onChange(newVal);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.isFav,
      builder: (context, value, _) {
        return IconButton(
          onPressed: _onPressed,
          icon: Icon(
            value ? Icons.favorite : Icons.favorite_border,
            color: widget.color,
          ),
          // icon: Icon(Icons.favorite),
          tooltip: "Fav",
        );
      },
    );
  }
}
