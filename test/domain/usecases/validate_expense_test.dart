import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/domain/usecases/validate_expense.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ValidateExpense', () {
    const usecase = ValidateExpense();

    test('is valid when every field is present and correct', () {
      final result = usecase(
        amount: 250,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );

      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('requires an amount', () {
      final result = usecase(
        amount: null,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );

      expect(result.isValid, isFalse);
      expect(result.errorFor('amount'), isNotNull);
    });

    test('requires the amount to be greater than 0', () {
      final zero = usecase(
        amount: 0,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );
      final negative = usecase(
        amount: -10,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );

      expect(zero.errorFor('amount'), isNotNull);
      expect(negative.errorFor('amount'), isNotNull);
    });

    test('requires a non-blank description', () {
      final missing = usecase(
        amount: 100,
        description: null,
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );
      final blank = usecase(
        amount: 100,
        description: '   ',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );

      expect(missing.errorFor('description'), isNotNull);
      expect(blank.errorFor('description'), isNotNull);
    });

    test('requires a category', () {
      final result = usecase(
        amount: 100,
        description: 'Lunch',
        category: null,
        date: DateTime(2026, 8, 15),
      );

      expect(result.errorFor('category'), isNotNull);
    });

    test('requires a date', () {
      final result = usecase(
        amount: 100,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: null,
      );

      expect(result.errorFor('date'), isNotNull);
    });

    test('reports every missing field at once', () {
      final result = usecase();

      expect(result.isValid, isFalse);
      expect(
        result.errors.keys,
        containsAll(['amount', 'description', 'category', 'date']),
      );
    });

    test('errorFor returns null for a field with no error', () {
      final result = usecase(
        amount: 100,
        description: 'Lunch',
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 15),
      );

      expect(result.errorFor('amount'), isNull);
    });
  });
}
