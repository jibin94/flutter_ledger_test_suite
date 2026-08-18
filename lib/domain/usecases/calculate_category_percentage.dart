import '../entities/expense.dart';
import '../entities/expense_category.dart';
import 'calculate_category_total.dart';
import 'calculate_total_expenses.dart';

/// Returns the share (0.0–1.0) of the grand total spent on [category].
///
/// Returns 0 when there are no expenses to avoid division by zero.
class CalculateCategoryPercentage {
  const CalculateCategoryPercentage({
    this._categoryTotal = const CalculateCategoryTotal(),
    this._totalExpenses = const CalculateTotalExpenses(),
  });

  final CalculateCategoryTotal _categoryTotal;
  final CalculateTotalExpenses _totalExpenses;

  double call(List<Expense> expenses, ExpenseCategory category) {
    final total = _totalExpenses(expenses);
    if (total <= 0) return 0;
    return _categoryTotal(expenses, category) / total;
  }
}
