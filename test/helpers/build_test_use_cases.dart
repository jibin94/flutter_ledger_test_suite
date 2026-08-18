import 'package:expense_tracker/core/di/injection_container.dart';
import 'package:expense_tracker/domain/usecases/add_expense.dart';
import 'package:expense_tracker/domain/usecases/calculate_category_percentage.dart';
import 'package:expense_tracker/domain/usecases/calculate_category_total.dart';
import 'package:expense_tracker/domain/usecases/calculate_monthly_expenses.dart';
import 'package:expense_tracker/domain/usecases/calculate_today_expenses.dart';
import 'package:expense_tracker/domain/usecases/calculate_total_expenses.dart';
import 'package:expense_tracker/domain/usecases/delete_expense.dart';
import 'package:expense_tracker/domain/usecases/filter_expenses_by_category.dart';
import 'package:expense_tracker/domain/usecases/filter_expenses_by_period.dart';
import 'package:expense_tracker/domain/usecases/get_expense_by_id.dart';
import 'package:expense_tracker/domain/usecases/get_expenses.dart';
import 'package:expense_tracker/domain/usecases/search_expenses.dart';
import 'package:expense_tracker/domain/usecases/update_expense.dart';
import 'package:expense_tracker/domain/usecases/validate_expense.dart';

import 'fake_expense_repository.dart';

/// Builds a real [ExpenseUseCases] bundle wired to an in-memory
/// [FakeExpenseRepository], so provider and widget tests exercise the actual
/// business logic without ever touching Hive.
ExpenseUseCases buildTestUseCases(FakeExpenseRepository repository) {
  const validate = ValidateExpense();
  return ExpenseUseCases(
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
}
