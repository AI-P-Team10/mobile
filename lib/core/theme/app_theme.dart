import 'package:flutter/material.dart';

import 'app_typography.dart';

abstract final class AppTheme {
  static const paleBlue = Color(0xFFEDF4FF);

  static const _background = Color(0xFFF5F6F8);
  static const _primary = Color(0xFF3182F6);
  static const _text = Color(0xFF191F28);
  static const _secondaryText = Color(0xFF647184);

  static final ThemeData light = _buildLight();

  static ThemeData _buildLight() {
    final theme = ThemeData(
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: _background,
      colorScheme: ColorScheme.fromSeed(seedColor: _primary).copyWith(
        primary: _primary,
        onPrimary: Colors.white,
        onSurface: _text,
        onSurfaceVariant: _secondaryText,
      ),
    );

    return theme.copyWith(
      textTheme: theme.textTheme.apply(bodyColor: _text, displayColor: _text),
    );
  }
}
