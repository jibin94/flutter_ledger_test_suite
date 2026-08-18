import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/presentation/pages/dashboard_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

Future<ExpenseProvider> _loadedProvider(FakeExpenseRepository repo) async {
  final provider = ExpenseProvider(buildTestUseCases(repo));
  await provider.loadExpenses();
  return provider;
}

Future<void> _pumpDashboard(WidgetTester tester, ExpenseProvider provider) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: MaterialApp(
        home: Scaffold(body: DashboardPage(onSeeAllExpenses: () {})),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows totals and transaction count computed from data',
      (tester) async {
    final today = DateTime.now();
    final repo = FakeExpenseRepository([
      buildExpense(
        id: '1',
        description: 'Lunch',
        amount: 250,
        category: ExpenseCategory.food,
        date: today,
      ),
      buildExpense(
        id: '2',
        description: 'Coffee',
        amount: 150,
        category: ExpenseCategory.travel,
        date: today,
      ),
      buildExpense(
        id: '3',
        description: 'Groceries',
        amount: 750,
        category: ExpenseCategory.shopping,
        date: today.subtract(const Duration(days: 5)),
      ),
    ]);
    final provider = await _loadedProvider(repo);

    await _pumpDashboard(tester, provider);

    // total (1150), today (400 = 250+150) and count (3) are each distinct
    // from every individual item/category amount, so each must be unique.
    expect(find.text('TOTAL SPENT'), findsOneWidget);
    expect(find.text('₹1,150'), findsOneWidget);
    expect(find.text('₹400'), findsOneWidget);
    expect(find.text('3'), findsOneWidget); // transaction count
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the category breakdown section when data exists',
      (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', amount: 300, category: ExpenseCategory.food),
      buildExpense(id: '2', amount: 900, category: ExpenseCategory.travel),
    ]);
    final provider = await _loadedProvider(repo);

    await _pumpDashboard(tester, provider);

    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
  });

  testWidgets('shows an empty state and hides the breakdown when there is no data',
      (tester) async {
    final provider = await _loadedProvider(FakeExpenseRepository());

    await _pumpDashboard(tester, provider);

    expect(find.text('Spending by category'), findsNothing);
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recent transactions list is capped at 4 items', (tester) async {
    final repo = FakeExpenseRepository(
      List.generate(6, (i) => buildExpense(id: 'e$i', description: 'Item $i')),
    );
    final provider = await _loadedProvider(repo);

    await _pumpDashboard(tester, provider);

    expect(find.text('Item 0'), findsOneWidget);
    expect(find.text('Item 5'), findsNothing);
  });

  testWidgets('shows an error state with a working retry button',
      (tester) async {
    final repo = FakeExpenseRepository()..failure = Exception('boom');
    final provider = ExpenseProvider(buildTestUseCases(repo));
    await provider.loadExpenses();

    await _pumpDashboard(tester, provider);

    expect(find.text('Something went wrong'), findsOneWidget);

    repo.failure = null; // repository recovers
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(provider.state, ViewState.loaded);
  });
}
