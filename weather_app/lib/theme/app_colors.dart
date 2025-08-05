import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Private constructor to prevent instantiation

  // Light Theme Colors
  static const Color primary = Color(0xFF42A5F5); // Blue
  static const Color accent = Color(0xFFFFC107); // Amber
  static const Color background = Color(0xFFF5F5F5); // Light Grey
  static const Color surface = Color(0xFFFFFFFF); // White
  static const Color error = Color(0xFFD32F2F); // Red
  static const Color textPrimary = Color(0xFF212121); // Dark Grey
  static const Color textSecondary = Color(0xFF757575); // Medium Grey

  // Dark Theme Colors
  static const Color darkPrimary = Color(0xFF90CAF9); // Light Blue
  static const Color darkAccent = Color(0xFFFFD54F); // Light Amber
  static const Color darkBackground = Color(0xFF121212); // Dark Grey
  static const Color darkSurface = Color(0xFF1E1E1E); // Darker Grey
  static const Color darkError = Color(0xFFEF9A9A); // Light Red
  static const Color darkTextPrimary = Color(0xFFFFFFFF); // White
  static const Color darkTextSecondary = Color(0xFFBDBDBD); // Light Grey
}
