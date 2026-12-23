import 'package:flutter/material.dart';

const ink = Color(0xFF121B2B);
const muted = Color(0xFF576271);
const canvas = Color(0xFFF5F6F2);
const line = Color(0xFFDEE2D8);
const lime = Color(0xFFBDE979);
const lilac = Color(0xFFE8DFFF);
const peach = Color(0xFFFFE3D6);
const mint = Color(0xFFE6F1E3);
const gold = Color(0xFFFFE69B);
const forest = Color(0xFF304C36);
const needsColor = Color(0xFF93C94C);
const wantsColor = Color(0xFF8E9CD4);
const savingsColor = Color(0xFFD5A458);

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

ThemeData balanciaTheme() {
  final theme = ThemeData(
    colorScheme: const ColorScheme.light(
      primary: forest,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: ink,
      outline: line,
    ),
    scaffoldBackgroundColor: canvas,
  );

  final text = theme.textTheme
      .apply(bodyColor: ink, displayColor: ink)
      .copyWith(
        displaySmall: const TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w800,
          letterSpacing: -2,
          height: 1.1,
          color: ink,
        ),
        headlineMedium: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
          height: 1.2,
          color: ink,
        ),
        titleLarge: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: ink,
        ),
        titleMedium: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: ink,
        ),
        titleSmall: const TextStyle(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        bodyLarge: const TextStyle(fontSize: 16, height: 1.5, color: ink),
        bodyMedium: const TextStyle(fontSize: 16, height: 1.5, color: muted),
        bodySmall: const TextStyle(fontSize: 14, height: 1.4, color: muted),
        labelLarge: const TextStyle(
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w700,
        ),
        labelMedium: const TextStyle(
          fontSize: 14,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: const TextStyle(
          fontSize: 12,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
      );
  return theme.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      titleTextStyle: text.titleLarge,
    ),
    chipTheme: theme.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: lime,
      showCheckmark: false,
      side: const BorderSide(color: line),
      shape: const StadiumBorder(),
      labelStyle: text.labelMedium!.copyWith(color: ink),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
    ),
    dividerTheme: const DividerThemeData(color: line),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minVerticalPadding: AppSpacing.md,
      minTileHeight: 64,
      horizontalTitleGap: AppSpacing.md,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
      leadingAndTrailingTextStyle: text.labelMedium!.copyWith(color: muted),
    ),
    dialogTheme: DialogThemeData(
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelSmall!.copyWith(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? ink : muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected) ? ink : muted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        textStyle: text.labelLarge,
        side: const BorderSide(color: line),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: text.labelMedium,
        minimumSize: const Size(48, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: canvas,
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD2D7CA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD2D7CA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: forest, width: 2),
      ),
    ),
  );
}
