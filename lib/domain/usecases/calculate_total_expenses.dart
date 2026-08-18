import '../entities/expense.dart';

/// Sums the amount of every expense in [expenses].
class CalculateTotalExpenses {
  const CalculateTotalExpenses();

  double call(List<Expense> expenses) =>
      expenses.fold(0.0, (sum, e) => sum + e.amount);
}
