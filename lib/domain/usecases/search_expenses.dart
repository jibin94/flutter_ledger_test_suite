import '../entities/expense.dart';

/// Filters [expenses] by a free-text [query], matching description or category.
///
/// A blank query returns the list unchanged. Matching is case-insensitive.
class SearchExpenses {
  const SearchExpenses();

  List<Expense> call(List<Expense> expenses, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return expenses;
    return expenses
        .where((e) =>
            e.description.toLowerCase().contains(q) ||
            e.category.label.toLowerCase().contains(q))
        .toList();
  }
}
