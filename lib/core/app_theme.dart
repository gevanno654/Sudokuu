import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';

/// Typography helpers that mirror the Sudoku Nusantara design system.
///
/// The bundled fonts are variable fonts, so every style sets both
/// [FontWeight] and the `wght` variation axis.
abstract final class AppTextStyles {
  static final TextStyle mono = TextStyle(
    fontFamily: 'SourceCodePro',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation('wght', 600)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

abstract final class AppTheme {
  static const _gold = Color(0xFFD97706);
  static const _goldContainer = Color(0xFFFEF3C7);
  static const _onGoldContainer = Color(0xFF92400E);
  static const _success = Color(0xFF15803D);
  static const _successContainer = Color(0xFFDCFCE7);
  static const _onSuccessContainer = Color(0xFF14532D);
  static const _playerDigit = Color(0xFF2563EB);
  static const _flashContainer = Color(0xFFD6E4FF);
  static const _playerDigitDark = Color(0xFF8AB4F8);
  static const _flashContainerDark = Color(0xFF1E3A5F);

  static AppColors _semantic(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return AppColors(
      gold: _gold,
      goldContainer: _goldContainer,
      onGoldContainer: _onGoldContainer,
      success: _success,
      successContainer: _successContainer,
      onSuccessContainer: _onSuccessContainer,
      playerDigit: dark ? _playerDigitDark : _playerDigit,
      flashContainer: dark ? _flashContainerDark : _flashContainer,
    );
  }

  static final ThemeData light = _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF004AC6),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF2563EB),
      onPrimaryContainer: Color(0xFFEEEFFF),
      secondary: Color(0xFF495C95),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFDBE1FF),
      onSecondaryContainer: Color(0xFF182D63),
      tertiary: Color(0xFF943700),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFFDBCD),
      onTertiaryContainer: Color(0xFF581E00),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF93000A),
      surface: Color(0xFFFAF8FF),
      onSurface: Color(0xFF191B23),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF3F3FE),
      surfaceContainer: Color(0xFFEDEDF9),
      surfaceContainerHigh: Color(0xFFE7E7F3),
      surfaceContainerHighest: Color(0xFFE1E2ED),
      onSurfaceVariant: Color(0xFF434655),
      outline: Color(0xFF737686),
      outlineVariant: Color(0xFFC3C6D7),
      inverseSurface: Color(0xFF2E3039),
      onInverseSurface: Color(0xFFF0F0FB),
      inversePrimary: Color(0xFFB4C5FF),
    ),
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB4C5FF),
      onPrimary: Color(0xFF002A78),
      primaryContainer: Color(0xFF2563EB),
      onPrimaryContainer: Color(0xFFEEEFFF),
      secondary: Color(0xFFB4C5FF),
      onSecondary: Color(0xFF182D63),
      secondaryContainer: Color(0xFF33467E),
      onSecondaryContainer: Color(0xFFA4B6F5),
      tertiary: Color(0xFFFFB596),
      onTertiary: Color(0xFF581E00),
      tertiaryContainer: Color(0xFFBC4800),
      onTertiaryContainer: Color(0xFFFFEDE6),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF11131B),
      onSurface: Color(0xFFE1E2ED),
      surfaceContainerLowest: Color(0xFF0C0E16),
      surfaceContainerLow: Color(0xFF191B23),
      surfaceContainer: Color(0xFF1D1F27),
      surfaceContainerHigh: Color(0xFF282A32),
      surfaceContainerHighest: Color(0xFF32343D),
      onSurfaceVariant: Color(0xFFC3C6D7),
      outline: Color(0xFF8D90A0),
      outlineVariant: Color(0xFF434655),
      inverseSurface: Color(0xFFE1E2ED),
      onInverseSurface: Color(0xFF2E3039),
      inversePrimary: Color(0xFF0053DB),
    ),
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'InstrumentSans',
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
        },
      ),
      extensions: <ThemeExtension<dynamic>>[_semantic(brightness)],
      textTheme: TextTheme(
        displayLarge: _style('Mulish', 40, 46, 800),
        displayMedium: _style('Mulish', 32, 38, 800),
        headlineLarge: _style('Mulish', 28, 34, 700),
        headlineMedium: _style('Mulish', 22, 28, 700),
        titleLarge: _style('Mulish', 18, 24, 700),
        titleMedium: _style('InstrumentSans', 16, 22, 600),
        bodyLarge: _style('InstrumentSans', 16, 24, 400),
        bodyMedium: _style('InstrumentSans', 14, 20, 400),
        bodySmall: _style('InstrumentSans', 12, 16, 400),
        labelLarge: _style('InstrumentSans', 14, 20, 600),
        labelMedium: _style('InstrumentSans', 12, 16, 600),
        labelSmall: _style('InstrumentSans', 11, 14, 500),
      ),
    );
  }

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    double weight,
  ) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: _weightOf(weight),
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static FontWeight _weightOf(double weight) {
    return switch (weight) {
      <= 400 => FontWeight.w400,
      <= 500 => FontWeight.w500,
      <= 600 => FontWeight.w600,
      <= 700 => FontWeight.w700,
      <= 800 => FontWeight.w800,
      _ => FontWeight.w900,
    };
  }
}