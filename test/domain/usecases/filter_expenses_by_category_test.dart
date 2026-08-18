import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/domain/usecases/filter_expenses_by_category.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('FilterExpensesByCategory', () {
    const usecase = FilterExpensesByCategory();
    final expenses = [
      buildExpense(id: '1', category: ExpenseCategory.food),
      buildExpense(id: '2', category: ExpenseCategory.travel),
      buildExpense(id: '3', category: ExpenseCategory.food),
    ];

    test('returns everything unchanged when category is null ("All")', () {
      expect(usecase(expenses, null), expenses);
    });

    test('returns only expenses matching the given category', () {
      final result = usecase(expenses, ExpenseCategory.food);

      expect(result.map((e) => e.id), ['1', '3']);
    });

    test('returns an empty list when no expense matches the category', () {
      final result = usecase(expenses, ExpenseCategory.bills);

      expect(result, isEmpty);
    });
  });
}
