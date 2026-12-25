import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color transparent = Color(0x00000000);
  static const Color primary = Color(0xFF1565C0);
  static const Color navy = Color(0xFF0F2942);
  static const Color lightBlueButton = Color(0xFFEAF4FF);
  static const Color background = Color(0xFFF8FAFC);
  static const Color text = Color(0xFF172B3A);
  static const Color mutedText = Color(0xFF64748B);
  static const Color navLabel = Color(0xFF394F65);
  static const Color border = Color(0xFFE2E8F0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color sosBackground = Color(0xFFFEF2F2);
  static const Color sosText = Color(0xFFDC2626);
  static const Color warningBackground = Color(0xFFFFF8E1);
  static const Color warningIcon = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF2E7D32);
  static const Color successBackground = Color(0xFFE8F5E9);
  static const Color splashSubtitle = Color(0xFFB8C9DC);
  static const Color splashProgressTrack = Color(0xFF2A4560);
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          secondary: AppColors.primary,
          onSecondary: AppColors.white,
          tertiary: AppColors.primary,
          onTertiary: AppColors.white,
          surface: AppColors.white,
          onSurface: AppColors.text,
          surfaceTint: AppColors.transparent,
          error: AppColors.error,
          onError: AppColors.white,
          outline: AppColors.border,
          outlineVariant: AppColors.border,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.text,
          surfaceTintColor: AppColors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          indicatorColor: AppColors.transparent,
          elevation: 0,
          height: 64,
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(
              color: AppColors.navLabel,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.primary);
            }
            return const IconThemeData(color: AppColors.mutedText);
          }),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: AppColors.text,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          titleMedium: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: TextStyle(
            color: AppColors.text,
            fontSize: 14,
          ),
          bodySmall: TextStyle(
            color: AppColors.mutedText,
            fontSize: 13,
          ),
          labelLarge: TextStyle(
            color: AppColors.primary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
        ),
      );
}
