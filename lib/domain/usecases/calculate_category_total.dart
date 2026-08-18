import '../entities/expense.dart';
import '../entities/expense_category.dart';

/// Sums the amount of expenses belonging to [category].
class CalculateCategoryTotal {
  const CalculateCategoryTotal();

  double call(List<Expense> expenses, ExpenseCategory category) => expenses
      .where((e) => e.category == category)
      .fold(0.0, (sum, e) => sum + e.amount);
}
