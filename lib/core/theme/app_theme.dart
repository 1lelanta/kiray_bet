import 'package:flutter/material.dart';

/// Provides the application's consistent light and dark themes.
abstract final class AppTheme {
  static const seedColor = Color(0xFF2E7D68);
  static const minTouchTarget = Size(48, 48);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    const cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    );
    final inputShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const minTargetStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(minTouchTarget),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: const CardThemeData(
        shape: cardShape,
        elevation: 1,
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      iconButtonTheme: const IconButtonThemeData(style: minTargetStyle),
      textButtonTheme: const TextButtonThemeData(style: minTargetStyle),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: minTargetStyle),
      filledButtonTheme: const FilledButtonThemeData(style: minTargetStyle),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: inputShape,
        enabledBorder: inputShape,
        focusedBorder: inputShape.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
