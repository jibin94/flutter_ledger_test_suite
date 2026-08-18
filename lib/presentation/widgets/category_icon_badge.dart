import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_visuals.dart';
import '../../domain/entities/expense_category.dart';

/// Rounded, mint-tinted badge showing a category's icon.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    required this.category,
    this.size = 42,
    this.radius = 14,
    this.iconSize = 21,
    this.background = AppColors.accentSoft,
    this.iconColor = AppColors.primary,
  });

  final ExpenseCategory category;
  final double size;
  final double radius;
  final double iconSize;
  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        CategoryVisuals.iconFor(category),
        size: iconSize,
        color: iconColor,
      ),
    );
  }
}
