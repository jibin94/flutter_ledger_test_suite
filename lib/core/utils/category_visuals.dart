import 'package:flutter/material.dart';

import '../../domain/entities/expense_category.dart';

/// Maps a domain [ExpenseCategory] to its presentation icon.
///
/// This mapping lives in the presentation/core layer so the domain enum stays
/// free of any Flutter dependency.
class CategoryVisuals {
  CategoryVisuals._();

  static IconData iconFor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.travel:
        return Icons.local_taxi;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag;
      case ExpenseCategory.bills:
        return Icons.receipt_long;
      case ExpenseCategory.other:
        return Icons.more_horiz;
    }
  }
}
