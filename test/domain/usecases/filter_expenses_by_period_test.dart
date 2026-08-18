import 'package:expense_tracker/domain/usecases/filter_expenses_by_period.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('FilterExpensesByPeriod', () {
    const usecase = FilterExpensesByPeriod();
    final expenses = [
      buildExpense(id: '1', date: DateTime(2026, 8, 1)),
      buildExpense(id: '2', date: DateTime(2026, 8, 31)),
      buildExpense(id: '3', date: DateTime(2026, 3, 15)),
      buildExpense(id: '4', date: DateTime(2025, 8, 15)),
    ];

    test('returns everything in the given year when month is omitted', () {
      final result = usecase(expenses, year: 2026);

      expect(result.map((e) => e.id), ['1', '2', '3']);
    });

    test('narrows to a single year + month when month is given', () {
      final result = usecase(expenses, year: 2026, month: 8);

      expect(result.map((e) => e.id), ['1', '2']);
    });

    test('returns an empty list when nothing matches the year', () {
      expect(usecase(expenses, year: 1999), isEmpty);
    });

    test('returns an empty list when the year matches but the month does not',
        () {
      expect(usecase(expenses, year: 2026, month: 12), isEmpty);
    });

    test('returns an empty list for an empty input', () {
      expect(usecase(const [], year: 2026), isEmpty);
    });
  });
}
