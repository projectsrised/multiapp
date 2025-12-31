import 'package:flutter/material.dart';

ThemeData light = ThemeData(
  fontFamily: 'Roboto',
  primaryColor: prime(),
  secondaryHeaderColor: const Color(0xFF000743),
  disabledColor: const Color(0xFFA0AEC0),
  brightness: Brightness.light,
  hintColor: const Color(0xFF5E6472),
  cardColor: Colors.white,
  shadowColor: Colors.black.withValues(alpha: 0.03),
  textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: prime())),
  colorScheme: ColorScheme.light(primary: prime(), secondary: prime()).copyWith(error: const Color(0xFFE84D4F), tertiary: const Color(0xFF334257)),
  popupMenuTheme: const PopupMenuThemeData(color: Colors.white, surfaceTintColor: Colors.white),

  floatingActionButtonTheme: FloatingActionButtonThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(500)), elevation: 5.5),

  dividerTheme: const DividerThemeData(thickness: 0.2, color: Color(0xFFA0A4A8)),
  scaffoldBackgroundColor: const Color(0xffFCFCFC),
);

Color prime() => const Color(0xFFC11515);
