import 'package:expense_tracker/domain/usecases/calculate_monthly_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('CalculateMonthlyExpenses', () {
    const usecase = CalculateMonthlyExpenses();
    final august = DateTime(2026, 8, 1);

    test('sums only expenses within the reference month', () {
      final expenses = [
        buildExpense(id: '1', amount: 250, date: DateTime(2026, 8, 1)),
        buildExpense(id: '2', amount: 420, date: DateTime(2026, 8, 31)),
        buildExpense(id: '3', amount: 1200, date: DateTime(2026, 7, 31)),
        buildExpense(id: '4', amount: 500, date: DateTime(2025, 8, 15)),
      ];

      expect(usecase(expenses, month: august), 670);
    });

    test('returns 0 when nothing matches the reference month', () {
      final expenses = [buildExpense(date: DateTime(2026, 1, 1))];

      expect(usecase(expenses, month: august), 0);
    });

    test('returns 0 for an empty list', () {
      expect(usecase(const [], month: august), 0);
    });
  });
}
