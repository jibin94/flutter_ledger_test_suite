import '../entities/expense.dart';

/// Sums the amount of expenses dated on the same calendar day as [now].
class CalculateTodayExpenses {
  const CalculateTodayExpenses();

  double call(List<Expense> expenses, {DateTime? now}) {
    final today = now ?? DateTime.now();
    return expenses
        .where((e) =>
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
