import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';
import '../../helpers/pump_ledger_app.dart';

/// Lets the Scaffold FAB's built-in show/hide animator finish, instead of
/// relying on a single zero-duration frame.
Future<void> _settleFab(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// The bottom nav's icons (size 24) can collide with the same [IconData]
/// used by an empty-state panel elsewhere on screen (e.g. Icons.receipt_long
/// on both the nav item and the dashboard's "no expenses" empty state) — so
/// tap by icon+size rather than icon alone.
Finder _navIcon(IconData icon) => find.byWidgetPredicate(
      (w) => w is Icon && w.icon == icon && w.size == 24,
    );

void main() {
  testWidgets('Home tab shows the FAB', (tester) async {
    final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
    await provider.loadExpenses();

    await pumpLedgerApp(tester, provider);

    expect(find.byKey(WidgetKeys.addExpenseFab), findsOneWidget);
  });

  testWidgets('Expenses tab shows the FAB', (tester) async {
    final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
    await provider.loadExpenses();
    await pumpLedgerApp(tester, provider);

    await tester.tap(_navIcon(Icons.receipt_long));
    await _settleFab(tester);

    expect(find.byKey(WidgetKeys.addExpenseFab), findsOneWidget);
  });

  testWidgets('Insights tab hides the FAB', (tester) async {
    final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
    await provider.loadExpenses();
    await pumpLedgerApp(tester, provider);

    await tester.tap(_navIcon(Icons.pie_chart));
    await _settleFab(tester);

    expect(find.byKey(WidgetKeys.addExpenseFab), findsNothing);
  });

  testWidgets('tapping the FAB opens the Add Expense form', (tester) async {
    final provider = ExpenseProvider(buildTestUseCases(FakeExpenseRepository()));
    await provider.loadExpenses();
    await pumpLedgerApp(tester, provider);

    await tester.tap(find.byKey(WidgetKeys.addExpenseFab));
    await _settleFab(tester);

    expect(find.text('Add expense'), findsOneWidget);
    expect(find.byKey(WidgetKeys.amountField), findsOneWidget);
  });

  testWidgets('navigating Home -> Expenses -> Home preserves data',
      (tester) async {
    final repo = FakeExpenseRepository([buildExpense(id: '1', description: 'Lunch')]);
    final provider = ExpenseProvider(buildTestUseCases(repo));
    await provider.loadExpenses();
    await pumpLedgerApp(tester, provider);

    await tester.tap(_navIcon(Icons.receipt_long));
    await _settleFab(tester);
    expect(find.text('Lunch'), findsWidgets);

    await tester.tap(_navIcon(Icons.home_rounded));
    await _settleFab(tester);
    expect(find.text('Lunch'), findsWidgets);
  });
}
