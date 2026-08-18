import 'package:flutter/material.dart';

import '../../domain/entities/expense_category.dart';
import 'app_colors.dart';

/// Chart colors for the Insights screen — a monochrome green scale, darkest
/// for the highest-priority slice down to a pale mint for the lightest.
class InsightColors {
  InsightColors._();

  static const Map<ExpenseCategory, Color> _categoryColors = {
    ExpenseCategory.food: Color(0xFF0F6B4E),
    ExpenseCategory.travel: Color(0xFF38916D),
    ExpenseCategory.shopping: Color(0xFF63AE8E),
    ExpenseCategory.bills: Color(0xFF93CBB1),
    ExpenseCategory.other: Color(0xFFC4E2D3),
  };

  static Color ofCategory(ExpenseCategory category) =>
      _categoryColors[category] ?? AppColors.primary;

  /// Deterministic color for a 1-12 calendar [month], darkest in January
  /// fading to lightest in December — so a month keeps its color even when
  /// other months are filtered out of the current view.
  static Color ofMonth(int month) {
    final t = (month - 1) / 11;
    return Color.lerp(AppColors.primaryDark, AppColors.accentMint, t)!;
  }
}
