import 'package:expense_tracker/domain/usecases/calculate_today_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('CalculateTodayExpenses', () {
    const usecase = CalculateTodayExpenses();
    final today = DateTime(2026, 8, 15);

    test('sums only expenses dated on the reference day', () {
      final expenses = [
        buildExpense(id: '1', amount: 250, date: DateTime(2026, 8, 15, 9)),
        buildExpense(id: '2', amount: 420, date: DateTime(2026, 8, 15, 23, 59)),
        buildExpense(id: '3', amount: 1200, date: DateTime(2026, 8, 14)),
      ];

      expect(usecase(expenses, now: today), 670);
    });

    test('ignores the time-of-day component, only the calendar day matters',
        () {
      final expenses = [
        buildExpense(date: DateTime(2026, 8, 15, 0, 1), amount: 100),
      ];

      expect(usecase(expenses, now: DateTime(2026, 8, 15, 23, 59)), 100);
    });

    test('returns 0 when nothing matches the reference day', () {
      final expenses = [buildExpense(date: DateTime(2026, 8, 1))];

      expect(usecase(expenses, now: today), 0);
    });

    test('returns 0 for an empty list', () {
      expect(usecase(const [], now: today), 0);
    });
  });
}
