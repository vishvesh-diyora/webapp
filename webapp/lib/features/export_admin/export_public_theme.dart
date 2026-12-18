import 'package:flutter/material.dart';

/// Minimal theme for hosted public sites (no runtime Google Fonts fetch).
abstract final class ExportPublicTheme {
  static ThemeData get data {
    const scheme = ColorScheme.light(
      primary: Color(0xFF4F46E5),
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      fontFamily: 'system-ui',
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}