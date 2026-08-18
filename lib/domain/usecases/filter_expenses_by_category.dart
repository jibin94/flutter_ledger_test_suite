import '../entities/expense.dart';
import '../entities/expense_category.dart';

/// Filters [expenses] to a single [category].
///
/// A `null` category means "All" and returns the list unchanged.
class FilterExpensesByCategory {
  const FilterExpensesByCategory();

  List<Expense> call(List<Expense> expenses, ExpenseCategory? category) {
    if (category == null) return expenses;
    return expenses.where((e) => e.category == category).toList();
  }
}
