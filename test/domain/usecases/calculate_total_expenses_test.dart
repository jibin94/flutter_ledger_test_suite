import 'package:expense_tracker/domain/usecases/calculate_total_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('CalculateTotalExpenses', () {
    const usecase = CalculateTotalExpenses();

    test('sums the amount of every expense', () {
      final expenses = [
        buildExpense(id: '1', amount: 250),
        buildExpense(id: '2', amount: 420),
        buildExpense(id: '3', amount: 1200),
      ];

      expect(usecase(expenses), 1870);
    });

    test('returns 0 for an empty list', () {
      expect(usecase(const []), 0);
    });

    test('handles a single expense', () {
      expect(usecase([buildExpense(amount: 99.5)]), 99.5);
    });
  });
}
