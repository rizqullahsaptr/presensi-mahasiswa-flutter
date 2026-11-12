import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Warna status kehadiran — semantik + label teks selalu ditampilkan
class StatusColors {
  static const hadir = AppColors.mediumBlue;
  static const izin = AppColors.navyAccent;
  static const sakit = AppColors.warning;
  static const alpha = AppColors.danger;

  static Color forStatus(String status) {
    switch (status) {
      case 'Hadir':
        return hadir;
      case 'Izin':
        return izin;
      case 'Sakit':
        return sakit;
      default:
        return alpha;
    }
  }
}

class AppTheme {
  static const Color primary = AppColors.navy;
  static const Color primaryDark = AppColors.navyAccent;
  static const Color background = AppColors.background;
  static const Color surface = AppColors.surface;
  static const Color onPrimary = Colors.white;
  static const Color textPrimary = AppColors.text;
  static const Color textSecondary = AppColors.textMuted;
  static const Color divider = AppColors.border;

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: primary,
          secondary: AppColors.mediumBlue,
          surface: surface,
          error: AppColors.danger,
        ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: const CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.md)),
      ),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        minimumSize: const Size.fromHeight(48),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: primary,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.powderBlue,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: primary,
      unselectedItemColor: textSecondary,
      backgroundColor: surface,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
