import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/providers/expense_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Manual DI: initialize Hive, register adapters, open the box, seed on first
  // launch, and wire the data source -> repository -> use cases.
  final container = await InjectionContainer.init();

  runApp(LedgerApp(useCases: container.useCases));
}

/// Root widget. Receives the already-wired use cases and creates the provider,
/// keeping construction of Hive/repositories out of the widget tree.
class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key, required this.useCases});

  final ExpenseUseCases useCases;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExpenseProvider(useCases)..loadExpenses(),
      child: MaterialApp(
        title: '${AppConstants.appName} Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomePage(),
      ),
    );
  }
}
