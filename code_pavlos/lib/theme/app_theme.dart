import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Το theme όλης της εφαρμογής. Χρήση: `MaterialApp(theme: AppTheme.light)`.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.primaryDark,
      onSecondary: Colors.white,
      error: AppColors.unhealthy,
      onError: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: AppColors.appBackground,
      textTheme: const TextTheme(
        titleLarge: AppTextStyles.title,
        titleMedium: AppTextStyles.heading,
        labelLarge: AppTextStyles.label,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBackground,
        foregroundColor: AppColors.text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.heading,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(
          color: AppColors.primary,
          pressedColor: AppColors.buttonPressed,
          labelColor: AppColors.buttonLabel,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonStyle(
          color: Colors.transparent,
          pressedColor: AppColors.background,
          labelColor: AppColors.primaryDark,
          side: const BorderSide(color: AppColors.primaryDark),
        ),
      ),
    );
  }

  /// Κοινή μορφή των κουμπιών με κείμενο. Το πάτημα αλλάζει το φόντο,
  /// χωρίς το εφέ κυματισμού του Material.
  static ButtonStyle _buttonStyle({
    required Color color,
    required Color pressedColor,
    required Color labelColor,
    BorderSide? side,
  }) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.pressed) ? pressedColor : color,
      ),
      foregroundColor: WidgetStatePropertyAll(labelColor),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      elevation: const WidgetStatePropertyAll(0),
      textStyle: const WidgetStatePropertyAll(AppTextStyles.label),
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      ),
      side: side == null ? null : WidgetStatePropertyAll(side),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.s),
        ),
      ),
    );
  }
}
