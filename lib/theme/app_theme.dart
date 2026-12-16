import 'package:flutter/material.dart';

// All colors of the app live here, so we change them in ONE place.
class AppColors {
  static const green = Color(0xFF0F6E50); // buttons, logo, links
  static const background = Color(0xFFF4F6F8); // page background
  static const textDark = Color(0xFF1A1A1A); // titles
  static const textGrey = Color(0xFF5F6670); // subtitles
  static const border = Color(0xFFD9DEE3); // input borders

  // used by the month calendar and the detail page
  static const greenLight = Color(0xFFD9EFE6);
  static const exam = Color(0xFFE8833A);
  static const event = Color(0xFF4A6FDC);
  static const meeting = Color(0xFF8B5CF6);
  static const examBg = Color(0xFFFDE8D8);
  static const bg = Color(0xFFF3F5F7);
  static const text = Color(0xFF1A1D21);
  static const muted = Color(0xFF6B7280);
}

// One theme for the whole app. Every screen reads from it.
class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
  );
}
