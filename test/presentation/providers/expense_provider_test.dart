import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

void main() {
  group('ExpenseProvider — loading', () {
    test('starts in initial state with no expenses', () {
      final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));

      expect(provider.state, ViewState.initial);
      expect(provider.allExpenses, isEmpty);
    });

    test('loadExpenses transitions to loaded and populates the list', () async {
      final repo = FakeExpenseRepository([buildExpense(id: '1'), buildExpense(id: '2')]);
      final provider = ExpenseProvider(buildTestUseCases(repo));

      await provider.loadExpenses();

      expect(provider.state, ViewState.loaded);
      expect(provider.allExpenses, hasLength(2));
    });

    test('loadExpenses transitions to error state on repository failure', () async {
      final repo = FakeExpenseRepository()..failure = Exception('boom');
      final provider = ExpenseProvider(buildTestUseCases(repo));

      await provider.loadExpenses();

      expect(provider.state, ViewState.error);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, isNotNull);
    });

    test('notifies listeners on load', () async {
      final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
      var notifications = 0;
      provider.addListener(() => notifications++);

      await provider.loadExpenses();

      expect(notifications, greaterThan(0));
    });
  });

  group('ExpenseProvider — dashboard aggregates', () {
    test('totalSpent, todaySpent and transactionCount are computed from data',
        () async {
      final today = DateTime.now();
      final repo = FakeExpenseRepository([
        buildExpense(id: '1', amount: 250, date: today),
        buildExpense(id: '2', amount: 420, date: today),
        buildExpense(id: '3', amount: 1200, date: today.subtract(const Duration(days: 5))),
      ]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      expect(provider.totalSpent, 1870);
      expect(provider.todaySpent, 670);
      expect(provider.transactionCount, 3);
    });

    test('categoryBreakdown excludes zero-spend categories and sorts descending',
        () async {
      final repo = FakeExpenseRepository([
        buildExpense(id: '1', amount: 300, category: ExpenseCategory.food),
        buildExpense(id: '2', amount: 900, category: ExpenseCategory.travel),
      ]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      final stats = provider.categoryBreakdown;

      expect(stats.map((s) => s.category), [ExpenseCategory.travel, ExpenseCategory.food]);
      expect(stats.every((s) => s.total > 0), isTrue);
      expect(stats.first.fractionOfMax, 1.0);
      expect(stats.last.shareOfTotal, closeTo(0.25, 1e-9));
    });

    test('recentTransactions never exceeds 4 items', () async {
      final repo = FakeExpenseRepository(
        List.generate(6, (i) => buildExpense(id: 'e$i')),
      );
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      expect(provider.recentTransactions, hasLength(4));
    });
  });

  group('ExpenseProvider — search & filter', () {
    late FakeExpenseRepository repo;
    late ExpenseProvider provider;

    setUp(() async {
      repo = FakeExpenseRepository([
        buildExpense(id: '1', description: 'Lunch', category: ExpenseCategory.food),
        buildExpense(id: '2', description: 'Uber Ride', category: ExpenseCategory.travel),
        buildExpense(id: '3', description: 'Groceries', category: ExpenseCategory.shopping),
      ]);
      provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();
    });

    test('visibleExpenses returns everything with no filter or query', () {
      expect(provider.visibleExpenses, hasLength(3));
    });

    test('searchExpenses narrows visibleExpenses by description/category', () {
      provider.searchExpenses('lunch');

      expect(provider.visibleExpenses.map((e) => e.id), ['1']);
    });

    test('clearSearch restores the full list', () {
      provider.searchExpenses('lunch');
      provider.clearSearch();

      expect(provider.query, isEmpty);
      expect(provider.visibleExpenses, hasLength(3));
    });

    test('filterByCategory narrows visibleExpenses', () {
      provider.filterByCategory(ExpenseCategory.travel);

      expect(provider.visibleExpenses.map((e) => e.id), ['2']);
    });

    test('search and category filter compose together', () {
      provider.filterByCategory(ExpenseCategory.food);
      provider.searchExpenses('groceries');

      expect(provider.hasVisibleResults, isFalse);
    });
  });

  group('ExpenseProvider — write operations', () {
    test('addExpense persists a valid expense and refreshes the list',
        () async {
      final repo = FakeExpenseRepository();
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      final result = await provider.addExpense(
        amount: 500,
        description: 'Dinner',
        category: ExpenseCategory.food,
        date: DateTime.now(),
      );

      expect(result.isValid, isTrue);
      expect(provider.allExpenses, hasLength(1));
      expect(repo.addedCalls, hasLength(1));
    });

    test('addExpense with invalid input returns errors and does not persist',
        () async {
      final repo = FakeExpenseRepository();
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      final result = await provider.addExpense(
        amount: 0,
        description: '',
        category: null,
        date: null,
      );

      expect(result.isValid, isFalse);
      expect(provider.allExpenses, isEmpty);
      expect(repo.addedCalls, isEmpty);
    });

    test('updateExpense persists changes and refreshes', () async {
      final existing = buildExpense(id: 'e1', amount: 100, description: 'Old');
      final repo = FakeExpenseRepository([existing]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      await provider.updateExpense(
        id: 'e1',
        amount: 999,
        description: 'New',
        category: existing.category,
        date: existing.date,
      );

      final updated = provider.expenseById('e1')!;
      expect(updated.amount, 999);
      expect(updated.description, 'New');
    });

    test('deleteExpense removes the item and refreshes', () async {
      final repo = FakeExpenseRepository([buildExpense(id: 'e1')]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      await provider.deleteExpense('e1');

      expect(provider.expenseById('e1'), isNull);
      expect(repo.deletedCalls, ['e1']);
    });

    test('a repository failure during add sets the error state', () async {
      final repo = FakeExpenseRepository();
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses(); // succeeds while the repo is healthy
      repo.failure = Exception('boom'); // now arm the failure for the write

      await provider.addExpense(
        amount: 100,
        description: 'X',
        category: ExpenseCategory.other,
        date: DateTime.now(),
      );

      expect(provider.hasError, isTrue);
    });
  });

  group('ExpenseProvider — insightsFor', () {
    test('month view breaks spend down by category with correct shares',
        () async {
      final year = DateTime.now().year;
      final repo = FakeExpenseRepository([
        buildExpense(id: '1', amount: 300, category: ExpenseCategory.food, date: DateTime(year, 8, 10)),
        buildExpense(id: '2', amount: 700, category: ExpenseCategory.travel, date: DateTime(year, 8, 20)),
        buildExpense(id: '3', amount: 5000, category: ExpenseCategory.bills, date: DateTime(year, 3, 1)),
      ]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      final insights = provider.insightsFor(year: year, month: 8);

      expect(insights.periodTotal, 1000);
      expect(insights.isYearView, isFalse);
      expect(insights.topLabel, 'Top category');
      expect(insights.topName, 'Travel');
      final food = insights.segments.firstWhere((s) => s.category == ExpenseCategory.food);
      expect(food.share, closeTo(0.3, 1e-9));
    });

    test('year view breaks spend down by month and finds the highest month',
        () async {
      final year = DateTime.now().year;
      final repo = FakeExpenseRepository([
        buildExpense(id: '1', amount: 100, date: DateTime(year, 1, 5)),
        buildExpense(id: '2', amount: 900, date: DateTime(year, 2, 5)),
      ]);
      final provider = ExpenseProvider(buildTestUseCases(repo));
      await provider.loadExpenses();

      final insights = provider.insightsFor(year: year, month: null);

      expect(insights.periodTotal, 1000);
      expect(insights.monthlyAverage, closeTo(1000 / 12, 1e-9));
      expect(insights.isYearView, isTrue);
      expect(insights.topLabel, 'Highest month');
      expect(insights.topName, 'Feb');
    });

    test('an empty period reports hasData == false', () async {
      final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
      await provider.loadExpenses();

      final insights = provider.insightsFor(year: 1999, month: 1);

      expect(insights.hasData, isFalse);
      expect(insights.segments, isEmpty);
    });
  });
}
