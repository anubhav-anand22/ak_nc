import 'package:flutter/rendering.dart';

String normalizedFlutterColorToCssRGB(
  Color color
) {
  final red = (color.r * 255).round();
  final green = (color.g * 255).round();
  final blue = (color.b * 255).round();

  if (color.a == 1.0) {
    return "rgb($red, $green, $blue)";
  } else {
    return "rgba($red, $green, $blue, ${color.a})";
  }
}
