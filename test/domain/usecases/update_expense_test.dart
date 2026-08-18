import 'package:expense_tracker/domain/usecases/update_expense.dart';
import 'package:expense_tracker/domain/usecases/validate_expense.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('UpdateExpense', () {
    test('persists a valid update through the repository', () async {
      final existing = buildExpense(id: 'e1', amount: 100);
      final repo = FakeExpenseRepository([existing]);
      final usecase = UpdateExpense(repo, const ValidateExpense());
      final updated = existing.copyWith(amount: 500);

      await usecase(updated);

      expect(repo.updatedCalls, [updated]);
    });

    test('throws ValidationException and never touches the repository '
        'when the amount is invalid', () async {
      final repo = FakeExpenseRepository();
      final usecase = UpdateExpense(repo, const ValidateExpense());
      final invalid = buildExpense(amount: -5);

      await expectLater(
        () => usecase(invalid),
        throwsA(isA<ValidationException>()),
      );
      expect(repo.updatedCalls, isEmpty);
    });

    test('propagates repository failures for otherwise-valid input',
        () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final usecase = UpdateExpense(repo, const ValidateExpense());

      expect(usecase(buildExpense()), throwsException);
    });
  });
}
