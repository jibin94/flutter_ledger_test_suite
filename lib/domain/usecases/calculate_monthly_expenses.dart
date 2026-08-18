import '../entities/expense.dart';

/// Sums the amount of expenses that fall within the same month as [month].
class CalculateMonthlyExpenses {
  const CalculateMonthlyExpenses();

  double call(List<Expense> expenses, {DateTime? month}) {
    final ref = month ?? DateTime.now();
    return expenses
        .where((e) => e.date.year == ref.year && e.date.month == ref.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
