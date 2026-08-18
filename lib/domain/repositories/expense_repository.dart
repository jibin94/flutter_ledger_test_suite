import '../entities/expense.dart';

/// Abstraction over expense persistence.
///
/// The domain depends only on this interface; the data layer provides the
/// Hive-backed implementation. Unit tests inject a fake to avoid touching Hive.
abstract class ExpenseRepository {
  /// Returns all stored expenses, newest first.
  Future<List<Expense>> getExpenses();

  /// Returns a single expense by [id], or `null` if none matches.
  Future<Expense?> getExpenseById(String id);

  /// Persists a new expense.
  Future<void> addExpense(Expense expense);

  /// Updates an existing expense (matched by id).
  Future<void> updateExpense(Expense expense);

  /// Removes the expense with the given [id].
  Future<void> deleteExpense(String id);
}
