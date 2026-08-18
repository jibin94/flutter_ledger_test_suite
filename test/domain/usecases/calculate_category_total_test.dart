import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/domain/usecases/calculate_category_total.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';

void main() {
  group('CalculateCategoryTotal', () {
    const usecase = CalculateCategoryTotal();

    test('sums only expenses in the given category', () {
      final expenses = [
        buildExpense(id: '1', amount: 250, category: ExpenseCategory.food),
        buildExpense(id: '2', amount: 420, category: ExpenseCategory.travel),
        buildExpense(id: '3', amount: 180, category: ExpenseCategory.food),
      ];

      expect(usecase(expenses, ExpenseCategory.food), 430);
    });

    test('returns 0 when no expense matches the category', () {
      final expenses = [
        buildExpense(category: ExpenseCategory.travel),
      ];

      expect(usecase(expenses, ExpenseCategory.bills), 0);
    });

    test('returns 0 for an empty list', () {
      expect(usecase(const [], ExpenseCategory.other), 0);
    });
  });
}
