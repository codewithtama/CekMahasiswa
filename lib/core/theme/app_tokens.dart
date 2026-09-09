import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();

  // ─── Light Mode Tokens (Academic Editorial) ───
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceElevatedLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textMutedLight = Color(0xFF64748B);
  static const Color accentLight = Color(0xFF1D4ED8);
  static const Color accentMutedLight = Color(0xFFEFF6FF);

  // ─── Dark Mode Tokens (Deep Obsidian Editorial) ───
  static const Color surfaceDark = Color(0xFF0B0F17);
  static const Color surfaceElevatedDark = Color(0xFF131A26);
  static const Color borderDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textMutedDark = Color(0xFF94A3B8);
  static const Color accentDark = Color(0xFF3B82F6);
  static const Color accentMutedDark = Color(0xFF1E293B);

  // Status tokens
  static const Color statusSuccess = Color(0xFF059669);
  static const Color statusSuccessBgLight = Color(0xFFECFDF5);
  static const Color statusSuccessBgDark = Color(0xFF064E3B);

  static const Color statusWarning = Color(0xFFD97706);
  static const Color statusWarningBgLight = Color(0xFFFFFBEB);
  static const Color statusWarningBgDark = Color(0xFF78350F);

  static const Color statusDanger = Color(0xFFDC2626);
  static const Color statusDangerBgLight = Color(0xFFFEF2F2);
  static const Color statusDangerBgDark = Color(0xFF7F1D1D);
}

extension AppThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get surfaceColor =>
      isDark ? AppTokens.surfaceDark : AppTokens.surfaceLight;

  Color get surfaceElevatedColor =>
      isDark ? AppTokens.surfaceElevatedDark : AppTokens.surfaceElevatedLight;

  Color get borderColor =>
      isDark ? AppTokens.borderDark : AppTokens.borderLight;

  Color get textPrimaryColor =>
      isDark ? AppTokens.textPrimaryDark : AppTokens.textPrimaryLight;

  Color get textMutedColor =>
      isDark ? AppTokens.textMutedDark : AppTokens.textMutedLight;

  Color get accentColor =>
      isDark ? AppTokens.accentDark : AppTokens.accentLight;

  Color get accentMutedColor =>
      isDark ? AppTokens.accentMutedDark : AppTokens.accentMutedLight;
}
