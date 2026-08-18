import 'package:expense_tracker/domain/usecases/delete_expense.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('DeleteExpense', () {
    test('deletes the expense with the given id', () async {
      final repo = FakeExpenseRepository([buildExpense(id: 'e1')]);
      final usecase = DeleteExpense(repo);

      await usecase('e1');

      expect(repo.deletedCalls, ['e1']);
    });

    test('propagates repository failures', () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final usecase = DeleteExpense(repo);

      expect(usecase('e1'), throwsException);
    });
  });
}
