import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/domain/usecases/search_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('SearchExpenses', () {
    const usecase = SearchExpenses();
    final expenses = [
      buildExpense(id: '1', description: 'Lunch', category: ExpenseCategory.food),
      buildExpense(id: '2', description: 'Uber Ride', category: ExpenseCategory.travel),
      buildExpense(id: '3', description: 'Groceries', category: ExpenseCategory.shopping),
    ];

    test('returns everything unchanged for a blank query', () {
      expect(usecase(expenses, ''), expenses);
      expect(usecase(expenses, '   '), expenses);
    });

    test('matches by description, case-insensitively', () {
      final result = usecase(expenses, 'lunch');

      expect(result.map((e) => e.id), ['1']);
    });

    test('matches by category label, case-insensitively', () {
      final result = usecase(expenses, 'TRAVEL');

      expect(result.map((e) => e.id), ['2']);
    });

    test('matches a partial substring', () {
      final result = usecase(expenses, 'roc');

      expect(result.map((e) => e.id), ['3']);
    });

    test('returns an empty list when nothing matches', () {
      expect(usecase(expenses, 'nonexistent'), isEmpty);
    });
  });
}
