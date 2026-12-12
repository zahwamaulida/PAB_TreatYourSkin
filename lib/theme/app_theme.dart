import 'package:flutter/material.dart';

class AppColors {
  static const cream = Color(0xFFFFF8F5);
  static const blush = Color(0xFFF9E1DD);
  static const rose = Color(0xFFD9808E);
  static const roseDark = Color(0xFFB65A6B);
  static const plum = Color(0xFF3F2540);
  static const plumLight = Color(0xFF8A4F6E);
  static const sage = Color(0xFF8DB8A6);
  static const sageDark = Color(0xFF4F8572);
  static const gold = Color(0xFFE6B877);
  static const amber = Color(0xFFF4A261);
  static const ink = Color(0xFF2E2230);
  static const muted = Color(0xFF8A7C88);
  static const line = Color(0xFFF0E2DE);
}

class AppText {
  static const heading = TextStyle(
      fontFamily: 'serif', fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.2);
  static const section = TextStyle(
      fontFamily: 'serif', fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.ink);
  static const title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink);
  static const body = TextStyle(fontSize: 14, color: AppColors.ink, height: 1.4);
  static const muted = TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.rose,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.roseDark,
      secondary: AppColors.sageDark,
      surface: AppColors.cream,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
    );
  }
}
