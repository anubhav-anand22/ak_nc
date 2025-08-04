import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_theme_extension.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  extensions: [
    AppThemeExtension(
      colors: AppColors(
        card: Color.fromARGB(255, 201, 231, 227),
        cardTxt: Color.fromARGB(255, 58, 58, 58),
        primary: Color.fromARGB(255, 149, 192, 186),
        primaryTxt: Color(0xFFF5F5F5),
        bg: Color.fromARGB(255, 209, 209, 209),
        txt: Color.fromARGB(255, 26, 26, 26),
        danger: Color(0xFFFF4C4C),
        dangerTxt: Color.fromARGB(255, 255, 255, 255),
        success: Color(0xFF4CAF50),
        successTxt: Color.fromARGB(255, 255, 255, 255),
      ),
    ),
  ],
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  extensions: [
    AppThemeExtension(
      colors: AppColors(
        card: Color.fromRGBO(58, 58, 58, 1),
        cardTxt: Color.fromRGBO(236, 236, 236, 1),
        primary: Color(0xFF2A9D8F),
        primaryTxt: Color.fromRGBO(236, 236, 236, 1),
        bg: Color.fromARGB(255, 0, 0, 0),
        txt: Color(0xFFF5F5F5),
        danger: Color(0xFFCF6679),
        dangerTxt: Color.fromARGB(255, 255, 255, 255),
        success: Color(0xFF81C784),
        successTxt: Color.fromARGB(255, 255, 255, 255),
        // card: Color(0xFFA7D4CE),
        // cardTxt: Color(0xFFF5F5F5),
        // primary: Color(0xFF2A9D8F),
        // primaryTxt: Color(0xFFF5F5F5),
      ),
    ),
  ],
);
