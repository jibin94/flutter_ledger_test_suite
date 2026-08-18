import 'package:hive_flutter/hive_flutter.dart';

import '../../data/datasources/expense_local_data_source.dart';
import '../../data/models/expense_model.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/calculate_category_percentage.dart';
import '../../domain/usecases/calculate_category_total.dart';
import '../../domain/usecases/calculate_monthly_expenses.dart';
import '../../domain/usecases/calculate_today_expenses.dart';
import '../../domain/usecases/calculate_total_expenses.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/filter_expenses_by_category.dart';
import '../../domain/usecases/filter_expenses_by_period.dart';
import '../../domain/usecases/get_expense_by_id.dart';
import '../../domain/usecases/get_expenses.dart';
import '../../domain/usecases/search_expenses.dart';
import '../../domain/usecases/update_expense.dart';
import '../../domain/usecases/validate_expense.dart';
import '../constants/app_constants.dart';

/// Immutable bundle of every use case the presentation layer needs.
///
/// Grouping them keeps the [ExpenseProvider] constructor small while still
/// injecting each use case individually (so they remain swappable in tests).
class ExpenseUseCases {
  const ExpenseUseCases({
    required this.getExpenses,
    required this.getExpenseById,
    required this.addExpense,
    required this.updateExpense,
    required this.deleteExpense,
    required this.calculateTotal,
    required this.calculateToday,
    required this.calculateMonthly,
    required this.calculateCategoryTotal,
    required this.calculateCategoryPercentage,
    required this.searchExpenses,
    required this.filterByCategory,
    required this.filterByPeriod,
    required this.validateExpense,
  });

  final GetExpenses getExpenses;
  final GetExpenseById getExpenseById;
  final AddExpense addExpense;
  final UpdateExpense updateExpense;
  final DeleteExpense deleteExpense;
  final CalculateTotalExpenses calculateTotal;
  final CalculateTodayExpenses calculateToday;
  final CalculateMonthlyExpenses calculateMonthly;
  final CalculateCategoryTotal calculateCategoryTotal;
  final CalculateCategoryPercentage calculateCategoryPercentage;
  final SearchExpenses searchExpenses;
  final FilterExpensesByCategory filterByCategory;
  final FilterExpensesByPeriod filterByPeriod;
  final ValidateExpense validateExpense;
}

/// Simple manual dependency injection.
///
/// No DI package: this class opens Hive, wires the data source -> repository ->
/// use cases, and exposes the resulting [ExpenseUseCases] bundle.
class InjectionContainer {
  InjectionContainer._(this._box, this.useCases);

  final Box<ExpenseModel> _box;
  final ExpenseUseCases useCases;

  /// Initializes Hive, registers the adapter, opens the box and wires
  /// everything together. Call once from `main()`.
  static Future<InjectionContainer> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    final box = await Hive.openBox<ExpenseModel>(AppConstants.expenseBoxName);
    return _wire(box);
  }

  static void _registerAdapters() {
    if (!Hive.isAdapterRegistered(AppConstants.expenseTypeId)) {
      Hive.registerAdapter(ExpenseModelAdapter());
    }
  }

  /// Wires an already-open [box] into a fully-built container.
  ///
  /// Exposed so integration/widget tests can supply an in-memory box.
  static Future<InjectionContainer> _wire(Box<ExpenseModel> box) async {
    final dataSource = ExpenseLocalDataSourceImpl(box);
    await dataSource.seedIfEmpty();

    final ExpenseRepository repository = ExpenseRepositoryImpl(dataSource);
    const validate = ValidateExpense();

    final useCases = ExpenseUseCases(
      getExpenses: GetExpenses(repository),
      getExpenseById: GetExpenseById(repository),
      addExpense: AddExpense(repository, validate),
      updateExpense: UpdateExpense(repository, validate),
      deleteExpense: DeleteExpense(repository),
      calculateTotal: const CalculateTotalExpenses(),
      calculateToday: const CalculateTodayExpenses(),
      calculateMonthly: const CalculateMonthlyExpenses(),
      calculateCategoryTotal: const CalculateCategoryTotal(),
      calculateCategoryPercentage: const CalculateCategoryPercentage(),
      searchExpenses: const SearchExpenses(),
      filterByCategory: const FilterExpensesByCategory(),
      filterByPeriod: const FilterExpensesByPeriod(),
      validateExpense: validate,
    );

    return InjectionContainer._(box, useCases);
  }

  /// Convenience for tests: build a container from a supplied open box.
  static Future<InjectionContainer> fromBox(Box<ExpenseModel> box) =>
      _wire(box);

  Future<void> dispose() async {
    await _box.close();
  }
}
