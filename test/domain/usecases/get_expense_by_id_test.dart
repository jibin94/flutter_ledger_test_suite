import 'package:expense_tracker/domain/usecases/get_expense_by_id.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('GetExpenseById', () {
    test('returns the matching expense', () async {
      final target = buildExpense(id: 'target', description: 'Groceries');
      final repo = FakeExpenseRepository([buildExpense(id: 'other'), target]);
      final usecase = GetExpenseById(repo);

      final result = await usecase('target');

      expect(result, target);
    });

    test('returns null when no expense matches the id', () async {
      final repo = FakeExpenseRepository([buildExpense(id: 'other')]);
      final usecase = GetExpenseById(repo);

      final result = await usecase('missing');

      expect(result, isNull);
    });

    test('propagates repository failures', () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final usecase = GetExpenseById(repo);

      expect(usecase('any'), throwsException);
    });
  });
}
