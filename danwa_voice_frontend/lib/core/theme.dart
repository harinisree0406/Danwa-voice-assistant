import 'package:flutter/material.dart';

class AppColors {
  // Estimated from the screenshots. Replace with Danwa's real hex codes.
  static const green = Color(0xFF0F5C4D);
  static const purple = Color(0xFF6C3CE9);
  static const background = Color(0xFFF3F7F6);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
    );