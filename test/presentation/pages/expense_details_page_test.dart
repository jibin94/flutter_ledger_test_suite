import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/presentation/pages/expense_details_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

Future<ExpenseProvider> _pumpDetailsOnStack(
  WidgetTester tester,
  FakeExpenseRepository repo,
  String expenseId,
) async {
  // The form pushed from "Edit" needs its Save button on-screen too.
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final provider = ExpenseProvider(buildTestUseCases(repo));
  await provider.loadExpenses();
  final navKey = GlobalKey<NavigatorState>();

  await tester.pumpWidget(
    ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: MaterialApp(
        navigatorKey: navKey,
        home: const Scaffold(body: Center(child: Text('Home'))),
      ),
    ),
  );
  navKey.currentState!.push(
    MaterialPageRoute(builder: (_) => ExpenseDetailsPage(expenseId: expenseId)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return provider;
}

void main() {
  testWidgets('shows amount, description, category, date, payment and note',
      (tester) async {
    final expense = buildExpense(
      id: 'e1',
      description: 'Groceries',
      amount: 1200,
      category: ExpenseCategory.shopping,
      note: 'Weekly run',
      paymentMethod: 'Card',
    );
    final repo = FakeExpenseRepository([expense]);

    await _pumpDetailsOnStack(tester, repo, 'e1');

    expect(find.text('₹1,200'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Shopping'), findsWidgets);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Weekly run'), findsOneWidget);
  });

  testWidgets('tapping Edit opens the pre-filled edit form', (tester) async {
    final expense = buildExpense(id: 'e1', description: 'Groceries', amount: 1200);
    final repo = FakeExpenseRepository([expense]);

    await _pumpDetailsOnStack(tester, repo, 'e1');
    await tester.tap(find.byKey(WidgetKeys.editExpenseButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Edit expense'), findsOneWidget);
    // The details page stays mounted underneath (maintainState), so its own
    // "Groceries" text is also in the tree — assert the form field directly.
    final descriptionField =
        tester.widget<TextField>(find.byKey(WidgetKeys.descriptionField));
    expect(descriptionField.controller!.text, 'Groceries');
    expect(find.text('1200'), findsOneWidget);
  });

  testWidgets('tapping Delete shows a confirmation dialog', (tester) async {
    final expense = buildExpense(id: 'e1', description: 'Groceries', amount: 1200);
    final repo = FakeExpenseRepository([expense]);

    await _pumpDetailsOnStack(tester, repo, 'e1');
    await tester.tap(find.byKey(WidgetKeys.deleteExpenseButton));
    await tester.pump();

    expect(find.text('Delete this expense?'), findsOneWidget);
    expect(find.textContaining('Groceries'), findsWidgets);
    expect(repo.deletedCalls, isEmpty);
  });

  testWidgets('Cancel dismisses the dialog without deleting', (tester) async {
    final expense = buildExpense(id: 'e1', description: 'Groceries', amount: 1200);
    final repo = FakeExpenseRepository([expense]);

    await _pumpDetailsOnStack(tester, repo, 'e1');
    await tester.tap(find.byKey(WidgetKeys.deleteExpenseButton));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(find.text('Delete this expense?'), findsNothing);
    expect(repo.deletedCalls, isEmpty);
  });

  testWidgets('confirming delete removes the expense and pops back',
      (tester) async {
    final expense = buildExpense(id: 'e1', description: 'Groceries', amount: 1200);
    final repo = FakeExpenseRepository([expense]);

    await _pumpDetailsOnStack(tester, repo, 'e1');
    await tester.tap(find.byKey(WidgetKeys.deleteExpenseButton));
    await tester.pump();
    await tester.tap(find.byKey(WidgetKeys.confirmDeleteButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.deletedCalls, ['e1']);
    expect(find.byKey(WidgetKeys.deleteExpenseButton), findsNothing);
  });
}
