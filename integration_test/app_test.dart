// Full end-to-end flows against the real app: real Hive persistence, real
// navigation, real widgets — no fakes. Requires a connected device/emulator
// or a configured desktop/web runner; run with:
//   flutter test integration_test/app_test.dart
import 'package:expense_tracker/core/constants/app_constants.dart';
import 'package:expense_tracker/core/constants/widget_keys.dart';
import 'package:expense_tracker/core/di/injection_container.dart';
import 'package:expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';

/// Wipes any Hive data left over from a previous run and launches the real
/// app, so every test starts from a deterministic first-launch state (the
/// sample data gets reseeded).
Future<void> _resetAndLaunch(WidgetTester tester) async {
  await Hive.initFlutter();
  if (await Hive.boxExists(AppConstants.expenseBoxName)) {
    await Hive.deleteBoxFromDisk(AppConstants.expenseBoxName);
  }
  final container = await InjectionContainer.init();
  await tester.pumpWidget(LedgerApp(useCases: container.useCases));
  await tester.pumpAndSettle();
}

/// The Save button sits below the fold on most phone screens, and the
/// keyboard (left open from the preceding text entry) shrinks the viewport
/// further, so the add/edit form's sliver won't have built the button yet.
/// Closing the keyboard first restores the full viewport before scrolling
/// the button into view.
Future<void> _tapSaveButton(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.dragUntilVisible(
    find.byKey(WidgetKeys.saveExpenseButton),
    find.byKey(WidgetKeys.addEditForm),
    const Offset(0, -300),
  );
  await tester.tap(find.byKey(WidgetKeys.saveExpenseButton));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Add Expense: dashboard -> FAB -> fill form -> appears in list',
      (tester) async {
    await _resetAndLaunch(tester);

    await tester.tap(find.byKey(WidgetKeys.addExpenseFab));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(WidgetKeys.amountField), '640');
    await tester.enterText(
      find.byKey(WidgetKeys.descriptionField),
      'Integration Test Dinner',
    );
    await tester.tap(find.byKey(const Key('category_option_Travel')));
    await tester.pumpAndSettle();
    await _tapSaveButton(tester);

    // Verify it appears in the full Expenses list.
    await tester.tap(find.byKey(WidgetKeys.navExpenses));
    await tester.pumpAndSettle();
    expect(find.text('Integration Test Dinner'), findsOneWidget);

    // Verify the dashboard reflects it too (as the most recent transaction).
    // "Recent transactions" sits below the fold under the summary and
    // category cards, so scroll it into view first.
    await tester.tap(find.byKey(WidgetKeys.navHome));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Integration Test Dinner'),
      find.byKey(WidgetKeys.dashboardList),
      const Offset(0, -300),
    );
    expect(find.text('Integration Test Dinner'), findsOneWidget);
  });

  testWidgets('Edit Expense: open from list -> change amount -> save -> verify',
      (tester) async {
    await _resetAndLaunch(tester);

    await tester.tap(find.byKey(WidgetKeys.navExpenses));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(WidgetKeys.editExpenseButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(WidgetKeys.amountField), '9999');
    await _tapSaveButton(tester);

    expect(find.text('₹9,999'), findsWidgets);
  });

  testWidgets('Delete Expense: open from list -> delete -> confirm -> removed',
      (tester) async {
    await _resetAndLaunch(tester);

    await tester.tap(find.byKey(WidgetKeys.navExpenses));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lunch').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(WidgetKeys.deleteExpenseButton));
    await tester.pumpAndSettle();
    expect(find.text('Delete this expense?'), findsOneWidget);

    await tester.tap(find.byKey(WidgetKeys.confirmDeleteButton));
    await tester.pumpAndSettle();

    expect(find.text('Lunch'), findsNothing);
  });

  testWidgets('Search: entering "Lunch" narrows the expenses list',
      (tester) async {
    await _resetAndLaunch(tester);

    await tester.tap(find.byKey(WidgetKeys.navExpenses));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(WidgetKeys.searchExpenseField), 'Lunch');
    await tester.pumpAndSettle();

    final listFinder = find.descendant(
      of: find.byKey(WidgetKeys.expenseList),
      matching: find.text('Lunch'),
    );
    expect(listFinder, findsOneWidget);
    expect(find.text('Uber Ride'), findsNothing);
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('Filter: selecting Food shows only Food expenses',
      (tester) async {
    await _resetAndLaunch(tester);

    await tester.tap(find.byKey(WidgetKeys.navExpenses));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(WidgetKeys.filterChip('Food')));
    await tester.pumpAndSettle();

    // Seeded Food items.
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    // Seeded non-Food items must be excluded.
    expect(find.text('Uber Ride'), findsNothing);
    expect(find.text('Groceries'), findsNothing);
    expect(find.text('Electricity Bill'), findsNothing);
  });
}
