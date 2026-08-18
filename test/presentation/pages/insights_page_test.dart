import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/presentation/pages/insights_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

Future<void> _pumpInsights(WidgetTester tester, FakeExpenseRepository repo) async {
  final provider = ExpenseProvider(buildTestUseCases(repo));
  await provider.loadExpenses();
  await tester.pumpWidget(
    ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: const MaterialApp(home: Scaffold(body: InsightsPage())),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('defaults to the current month and shows its category breakdown',
      (tester) async {
    final now = DateTime.now();
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', amount: 300, date: DateTime(now.year, now.month, 10)),
    ]);

    await _pumpInsights(tester, repo);

    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('BY CATEGORY'), findsOneWidget);
    expect(find.text('₹300'), findsWidgets); // period total + legend row
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching to the Year chip breaks spend down by month',
      (tester) async {
    final now = DateTime.now();
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', amount: 500, date: DateTime(now.year, 1, 5)),
      buildExpense(id: '2', amount: 300, date: DateTime(now.year, now.month, 10)),
    ]);

    await _pumpInsights(tester, repo);
    await tester.tap(find.byKey(WidgetKeys.insightsMonthChip('Year')));
    await tester.pump();

    expect(find.text('BY MONTH'), findsOneWidget);
    // _StatCard renders its label via .toUpperCase().
    expect(find.text('HIGHEST MONTH'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an empty state for a period with no expenses',
      (tester) async {
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', date: DateTime(2000, 1, 1)),
    ]);

    await _pumpInsights(tester, repo); // defaults to the CURRENT month/year

    expect(find.text('No expenses in this period'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching year chips updates the period label', (tester) async {
    final now = DateTime.now();
    final repo = FakeExpenseRepository([
      buildExpense(id: '1', amount: 100, date: DateTime(now.year - 1, now.month, 5)),
    ]);

    await _pumpInsights(tester, repo);
    await tester.tap(find.byKey(WidgetKeys.insightsYearChip(now.year - 1)));
    await tester.pump();

    expect(find.text('₹100'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
