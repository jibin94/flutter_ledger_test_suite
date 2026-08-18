import 'package:expense_tracker/presentation/pages/home_page.dart';
import 'package:expense_tracker/presentation/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Pumps the full app shell ([HomePage]) with an already-loaded [provider].
///
/// Widget tests use this instead of `LedgerApp` so they never trigger the
/// real Hive-backed bootstrap in `main.dart`.
Future<void> pumpLedgerApp(WidgetTester tester, ExpenseProvider provider) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<ExpenseProvider>.value(
      value: provider,
      child: const MaterialApp(home: HomePage()),
    ),
  );
  await tester.pump();
}
