import '../entities/expense.dart';

/// Filters [expenses] to a given calendar [year], optionally narrowed to a
/// single [month] (1-12). A `null` month returns everything in that year.
///
/// Backs the Insights screen's year/month period selection.
class FilterExpensesByPeriod {
  const FilterExpensesByPeriod();

  List<Expense> call(List<Expense> expenses, {required int year, int? month}) {
    return expenses
        .where((e) =>
            e.date.year == year && (month == null || e.date.month == month))
        .toList();
  }
}
