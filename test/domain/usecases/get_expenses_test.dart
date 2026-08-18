import 'package:expense_tracker/domain/usecases/get_expenses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('GetExpenses', () {
    test('returns every expense from the repository', () async {
      final repo = FakeExpenseRepository([
        buildExpense(id: '1'),
        buildExpense(id: '2'),
      ]);
      final usecase = GetExpenses(repo);

      final result = await usecase();

      expect(result, hasLength(2));
      expect(result.map((e) => e.id), containsAll(['1', '2']));
    });

    test('returns an empty list when the repository has no expenses',
        () async {
      final usecase = GetExpenses(FakeExpenseRepository());

      final result = await usecase();

      expect(result, isEmpty);
    });

    test('propagates repository failures', () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final usecase = GetExpenses(repo);

      expect(usecase(), throwsException);
    });
  });
}
