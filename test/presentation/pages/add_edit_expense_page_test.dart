import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/domain/entities/expense_category.dart';
import 'package:expense_tracker/presentation/pages/add_edit_expense_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/build_test_use_cases.dart';
import '../../helpers/expense_factory.dart';
import '../../helpers/fake_expense_repository.dart';

/// Pumps a real navigation stack (Home -> the form) so the form can call
/// `Navigator.pop()` on success without throwing.
Future<ExpenseProvider> _pumpFormOnStack(
  WidgetTester tester,
  FakeExpenseRepository repo, {
  Widget Function()? formBuilder,
}) async {
  // The form's Save button sits at the bottom of a scrollable ListView and
  // won't be built until scrolled into view at the default 800x600 test
  // surface. Use a tall viewport so the whole form fits without scrolling.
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
    MaterialPageRoute(builder: (_) => (formBuilder ?? () => const AddEditExpensePage())()),
  );
  // Bounded pumps (not pumpAndSettle): a focused TextField's blinking-cursor
  // timer keeps scheduling frames indefinitely, which pumpAndSettle would
  // wait out for its full timeout instead of converging.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return provider;
}

void main() {
  testWidgets('shows validation errors and does not submit when fields are empty',
      (tester) async {
    final repo = FakeExpenseRepository();
    await _pumpFormOnStack(tester, repo);

    await tester.tap(find.byKey(WidgetKeys.saveExpenseButton));
    await tester.pump();

    expect(find.text('Amount is required'), findsOneWidget);
    expect(find.text('Description is required'), findsOneWidget);
    expect(repo.addedCalls, isEmpty);
    // Still on the form (Home stays mounted underneath regardless of pop, so
    // its presence isn't a useful signal — the form's own button is).
    expect(find.byKey(WidgetKeys.saveExpenseButton), findsOneWidget);
  });

  testWidgets('submits a valid new expense and pops back', (tester) async {
    final repo = FakeExpenseRepository();
    await _pumpFormOnStack(tester, repo);

    await tester.enterText(find.byKey(WidgetKeys.amountField), '500');
    await tester.enterText(find.byKey(WidgetKeys.descriptionField), 'Dinner');
    await tester.tap(find.byKey(const Key('category_option_Travel')));
    await tester.pump();
    await tester.tap(find.byKey(WidgetKeys.saveExpenseButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.addedCalls, hasLength(1));
    expect(repo.addedCalls.single.description, 'Dinner');
    expect(repo.addedCalls.single.amount, 500);
    expect(repo.addedCalls.single.category, ExpenseCategory.travel);
    // Form popped: its own button is gone (Home is always mounted, so its
    // presence alone wouldn't prove the pop happened).
    expect(find.byKey(WidgetKeys.saveExpenseButton), findsNothing);
  });

  testWidgets('pre-fills fields when editing and saves changes', (tester) async {
    final existing = buildExpense(
      id: 'e1',
      description: 'Old desc',
      amount: 100,
      category: ExpenseCategory.food,
    );
    final repo = FakeExpenseRepository([existing]);
    await _pumpFormOnStack(
      tester,
      repo,
      formBuilder: () => AddEditExpensePage(existing: existing),
    );

    expect(find.text('Old desc'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('Edit expense'), findsOneWidget);

    await tester.enterText(find.byKey(WidgetKeys.amountField), '999');
    await tester.tap(find.byKey(WidgetKeys.saveExpenseButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.updatedCalls, hasLength(1));
    expect(repo.updatedCalls.single.amount, 999);
    expect(repo.updatedCalls.single.id, 'e1');
    expect(find.byKey(WidgetKeys.saveExpenseButton), findsNothing);
  });
}
