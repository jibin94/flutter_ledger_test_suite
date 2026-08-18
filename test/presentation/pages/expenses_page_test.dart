import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/presentation/pages/expenses_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

Future<ExpenseProvider> _pumpExpenses(
  WidgetTester tester,
  FakeExpenseRepository repo,
) async {
  final provider = ExpenseProvider(buildTestUseCases(repo));
  await provider.loadExpenses();
  await tester.pumpWidget(
    ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: const MaterialApp(home: Scaffold(body: ExpensesPage())),
    ),
  );
  await tester.pump();
  return provider;
}

void main() {
  testWidgets('lists every expense with the expense_list key', (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', description: 'Lunch'),
      buildExpense(id: '2', description: 'Uber Ride'),
    ]);

    await _pumpExpenses(tester, repo);

    expect(find.byKey(WidgetKeys.expenseList), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Uber Ride'), findsOneWidget);
  });

  testWidgets('typing in the search field narrows the list', (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', description: 'Lunch'),
      buildExpense(id: '2', description: 'Uber Ride'),
    ]);

    await _pumpExpenses(tester, repo);
    await tester.enterText(find.byKey(WidgetKeys.searchExpenseField), 'lunch');
    await tester.pump();

    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Uber Ride'), findsNothing);
  });

  testWidgets('tapping a category chip narrows the list', (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', description: 'Lunch', category: ExpenseCategory.food),
      buildExpense(id: '2', description: 'Uber Ride', category: ExpenseCategory.travel),
    ]);

    await _pumpExpenses(tester, repo);
    await tester.tap(find.byKey(WidgetKeys.filterChip('Food')));
    await tester.pump();

    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Uber Ride'), findsNothing);
  });

  testWidgets('shows an empty state when the search has no matches',
      (tester) async {
    final repo = FakeExpenseRepository([buildExpense(id: '1', description: 'Lunch')]);

    await _pumpExpenses(tester, repo);
    await tester.enterText(
      find.byKey(WidgetKeys.searchExpenseField),
      'nonexistent',
    );
    await tester.pump();

    expect(find.text('No expenses found'), findsOneWidget);
    expect(find.byKey(WidgetKeys.expenseList), findsNothing);
  });

  testWidgets('shows an empty state when a category filter has no matches',
      (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', description: 'Lunch', category: ExpenseCategory.food),
    ]);

    await _pumpExpenses(tester, repo);
    await tester.tap(find.byKey(WidgetKeys.filterChip('Bills')));
    await tester.pump();

    expect(find.text('No expenses found'), findsOneWidget);
    expect(find.textContaining('No Bills expenses yet'), findsOneWidget);
  });

  testWidgets('the clear (x) button resets the search field', (tester) async {
    final repo = FakeExpenseRepository([buildExpense(id: '1', description: 'Lunch')]);
    final provider = await _pumpExpenses(tester, repo);

    await tester.enterText(find.byKey(WidgetKeys.searchExpenseField), 'xyz');
    await tester.pump();
    expect(provider.query, 'xyz');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(provider.query, isEmpty);
    expect(find.text('Lunch'), findsOneWidget);
  });
}
