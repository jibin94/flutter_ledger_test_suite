/// Categories an [Expense] can belong to.
///
/// Pure domain type — it carries no Flutter/UI concerns (icons, colors).
/// Presentation maps each value to its visuals separately.
enum ExpenseCategory {
  food,
  travel,
  shopping,
  bills,
  other;

  /// Human-readable label used across the UI and in search.
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.travel:
        return 'Travel';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.bills:
        return 'Bills';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  /// Resolve a category from its stored/label string. Falls back to [other].
  static ExpenseCategory fromLabel(String value) {
    final normalized = value.trim().toLowerCase();
    return ExpenseCategory.values.firstWhere(
      (c) => c.label.toLowerCase() == normalized || c.name == normalized,
      orElse: () => ExpenseCategory.other,
    );
  }
}
