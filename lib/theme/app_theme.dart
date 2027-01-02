import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String disp = 'Nunito';
  static const String sans = 'Nunito';
  static const String round = 'Nunito';

  static ThemeData get dark => _build(Brightness.dark, GymColors.dark);
  static ThemeData get amoled => _build(Brightness.dark, GymColors.amoled);
  static ThemeData get light => _build(Brightness.light, GymColors.light);

  static ThemeData _build(Brightness brightness, GymColors gc) {
    final base = ThemeData(brightness: brightness, useMaterial3: true, fontFamily: sans);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: gc.magenta,
      onPrimary: gc.onMagenta,
      primaryContainer: gc.magentaSoft,
      onPrimaryContainer: gc.text,
      secondary: gc.teal,
      onSecondary: gc.onTeal,
      secondaryContainer: gc.tealSoft,
      onSecondaryContainer: gc.text,
      tertiary: gc.lavender,
      onTertiary: gc.onLavender,
      tertiaryContainer: gc.lavenderSoft,
      onTertiaryContainer: gc.text,
      error: gc.danger,
      onError: gc.onMagenta,
      surface: gc.bgRaised,
      onSurface: gc.text,
      surfaceContainerLowest: gc.bg,
      surfaceContainerLow: gc.bgRaised,
      surfaceContainer: gc.bgRaised,
      surfaceContainerHigh: gc.bgRaised2,
      surfaceContainerHighest: gc.mutedFill,
      onSurfaceVariant: gc.textSecondary,
      outline: gc.border,
      outlineVariant: gc.border.withValues(alpha: gc.isLight ? 0.28 : 0.14),
    );
    return base.copyWith(
      scaffoldBackgroundColor: gc.bg,
      colorScheme: scheme,
      textTheme: base.textTheme.apply(fontFamily: sans, bodyColor: gc.text, displayColor: gc.text),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      dividerColor: gc.border.withValues(alpha: gc.isLight ? 0.24 : 0.16),
      cardTheme: CardThemeData(
        color: gc.bgRaised,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: gc.border.withValues(alpha: gc.isLight ? 1 : 0.16),
            width: gc.cardBorderWidth,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: gc.magenta,
          foregroundColor: gc.onMagenta,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: gc.border, width: gc.cardBorderWidth),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: gc.text,
          side: BorderSide(color: gc.border, width: gc.denseBorderWidth),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStatePropertyAll(gc.border),
        trackOutlineWidth: WidgetStatePropertyAll(gc.denseBorderWidth),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? gc.teal : gc.bgRaised2,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? gc.onTeal : gc.textSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: gc.bgRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: gc.border.withValues(alpha: gc.isLight ? 1 : 0.2),
            width: gc.cardBorderWidth,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: gc.bgRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        hourMinuteColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? gc.tealSoft : gc.bgRaised2,
        ),
        hourMinuteTextColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? gc.teal : gc.text,
        ),
        dayPeriodColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? gc.tealSoft : Colors.transparent,
        ),
        dayPeriodTextColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? gc.teal : gc.textSecondary,
        ),
        dayPeriodBorderSide: BorderSide(color: gc.border),
        helpTextStyle: TextStyle(
          fontFamily: sans,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: gc.textSecondary,
        ),
        entryModeIconColor: gc.textSecondary,
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: gc.textSecondary),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: gc.teal),
      ),
      extensions: [gc],
    );
  }

  static TextStyle d(
    double size, {
    FontWeight weight = FontWeight.w900,
    Color? color,
    double? letterSpacing,
    double height = 1.0,
  }) => TextStyle(
    fontFamily: disp,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing ?? -0.4,
    height: height,
  );

  static TextStyle f(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? letterSpacing,
    double height = 1.15,
  }) => TextStyle(
    fontFamily: round,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  static TextStyle s(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
    double height = 1.35,
  }) => TextStyle(
    fontFamily: sans,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );
}
