import 'package:flutter/material.dart';

/// Palette taken from the Ledger design reference.
class AppColors {
  AppColors._();

  /// Primary brand green.
  static const Color primary = Color(0xFF0F6B4E);
  static const Color primaryDark = Color(0xFF0C5A42);

  /// Light mint used for icon chips / accents.
  static const Color accentSoft = Color(0xFFE6F1EC);
  static const Color accentMint = Color(0xFFA8D6C2);

  /// Surfaces & backgrounds.
  static const Color scaffold = Color(0xFFF4F6F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE7EBE8);
  static const Color divider = Color(0xFFF0F3F1);
  static const Color track = Color(0xFFEDF1EF);

  /// Typography.
  static const Color textPrimary = Color(0xFF15201B);
  static const Color textSecondary = Color(0xFF6E7C75);
  static const Color textTertiary = Color(0xFF9AA8A1);
  static const Color textMuted = Color(0xFF4A574F);

  /// Destructive.
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerSoft = Color(0xFFFBEDEC);
  static const Color dangerBorder = Color(0xFFE9D5D3);
}
