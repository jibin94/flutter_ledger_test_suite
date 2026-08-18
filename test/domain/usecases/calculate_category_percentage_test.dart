import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/domain/usecases/calculate_category_percentage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('CalculateCategoryPercentage', () {
    const usecase = CalculateCategoryPercentage();

    test('returns the share of the grand total for the category', () {
      final expenses = [
        buildExpense(id: '1', amount: 250, category: ExpenseCategory.food),
        buildExpense(id: '2', amount: 750, category: ExpenseCategory.travel),
      ];

      expect(usecase(expenses, ExpenseCategory.food), closeTo(0.25, 1e-9));
      expect(usecase(expenses, ExpenseCategory.travel), closeTo(0.75, 1e-9));
    });

    test('returns 1.0 when the category is the entire total', () {
      final expenses = [buildExpense(amount: 500, category: ExpenseCategory.bills)];

      expect(usecase(expenses, ExpenseCategory.bills), 1.0);
    });

    test('returns 0 when the category has no spend', () {
      final expenses = [buildExpense(category: ExpenseCategory.food)];

      expect(usecase(expenses, ExpenseCategory.travel), 0);
    });

    test('returns 0 for an empty list instead of dividing by zero', () {
      expect(usecase(const [], ExpenseCategory.other), 0);
    });
  });
}
