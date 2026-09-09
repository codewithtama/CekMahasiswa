import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final baseTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppTokens.surfaceLight,
      colorScheme: const ColorScheme.light(
        primary: AppTokens.accentLight,
        onPrimary: Colors.white,
        primaryContainer: AppTokens.accentMutedLight,
        onPrimaryContainer: AppTokens.accentLight,
        surface: AppTokens.surfaceLight,
        surfaceContainerLow: AppTokens.surfaceLight,
        surfaceContainerHighest: AppTokens.borderLight,
        outline: AppTokens.borderLight,
        outlineVariant: AppTokens.borderLight,
        onSurface: AppTokens.textPrimaryLight,
        onSurfaceVariant: AppTokens.textMutedLight,
      ),
    );

    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppTokens.textPrimaryLight,
        displayColor: AppTokens.textPrimaryLight,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppTokens.textPrimaryLight),
        titleTextStyle: TextStyle(
          color: AppTokens.textPrimaryLight,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppTokens.surfaceElevatedLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTokens.borderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceElevatedLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.borderLight, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.borderLight, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.accentLight, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        side: const BorderSide(color: AppTokens.borderLight, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData get darkTheme {
    final baseTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppTokens.surfaceDark,
      colorScheme: const ColorScheme.dark(
        primary: AppTokens.accentDark,
        onPrimary: Colors.white,
        primaryContainer: AppTokens.accentMutedDark,
        onPrimaryContainer: AppTokens.accentDark,
        surface: AppTokens.surfaceDark,
        surfaceContainerLow: AppTokens.surfaceDark,
        surfaceContainerHighest: AppTokens.borderDark,
        outline: AppTokens.borderDark,
        outlineVariant: AppTokens.borderDark,
        onSurface: AppTokens.textPrimaryDark,
        onSurfaceVariant: AppTokens.textMutedDark,
      ),
    );

    return baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppTokens.textPrimaryDark,
        displayColor: AppTokens.textPrimaryDark,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppTokens.textPrimaryDark),
        titleTextStyle: TextStyle(
          color: AppTokens.textPrimaryDark,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppTokens.surfaceElevatedDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTokens.borderDark, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceElevatedDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.borderDark, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.borderDark, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTokens.accentDark, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        side: const BorderSide(color: AppTokens.borderDark, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
