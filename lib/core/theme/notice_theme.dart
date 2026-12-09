import 'package:flutter/material.dart';

class NoticeTheme {
  static const cyan = Color(0xFF0E7490);
  static const cyanBright = Color(0xFF0891B2);
  static const lightSurface = Color(0xFFF4FAFC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightUnread = Color(0xFFE6F6FA);
  static const darkBackground = Color(0xFF0B1B23);
  static const darkCard = Color(0xFF132A35);
  static const darkUnread = Color(0xFF17404C);
  static const darkText = Color(0xFF0F2530);
  static const muted = Color(0xFF526570);
  static const border = Color(0xFFD5E5EB);
  static const error = Color(0xFFC62A2F);

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: lightSurface,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cyanBright,
      surface: lightCard,
      error: error,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: darkText, height: 1.45),
      bodyMedium: TextStyle(color: darkText, height: 1.4),
      titleMedium: TextStyle(color: darkText, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: darkText,
    ),
  );

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CC4DE),
      brightness: Brightness.dark,
      surface: darkCard,
      error: const Color(0xFFFF7B7F),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFE6F6FA), height: 1.45),
      bodyMedium: TextStyle(color: Color(0xFFE6F6FA), height: 1.4),
      titleMedium: TextStyle(
        color: Color(0xFFE6F6FA),
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
