import 'package:expense_tracker/domain/usecases/add_expense.dart';
import 'package:expense_tracker/domain/usecases/validate_expense.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('AddExpense', () {
    test('persists a valid expense through the repository', () async {
      final repo = FakeExpenseRepository();
      final usecase = AddExpense(repo, const ValidateExpense());
      final expense = buildExpense(id: 'new', amount: 250);

      await usecase(expense);

      expect(repo.addedCalls, [expense]);
    });

    test('throws ValidationException and never touches the repository '
        'when the amount is invalid', () async {
      final repo = FakeExpenseRepository();
      final usecase = AddExpense(repo, const ValidateExpense());
      final expense = buildExpense(amount: 0);

      await expectLater(
        () => usecase(expense),
        throwsA(isA<ValidationException>()),
      );
      expect(repo.addedCalls, isEmpty);
    });

    test('throws ValidationException when the description is blank',
        () async {
      final repo = FakeExpenseRepository();
      final usecase = AddExpense(repo, const ValidateExpense());
      final expense = buildExpense(description: '   ');

      try {
        await usecase(expense);
        fail('expected a ValidationException');
      } on ValidationException catch (e) {
        expect(e.errors.containsKey('description'), isTrue);
      }
      expect(repo.addedCalls, isEmpty);
    });

    test('propagates repository failures for otherwise-valid input',
        () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final usecase = AddExpense(repo, const ValidateExpense());

      expect(usecase(buildExpense()), throwsException);
    });
  });
}
