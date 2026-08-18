import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import 'validate_expense.dart';

/// Adds a new expense after validating it.
///
/// Validation lives in [ValidateExpense] so it can be unit tested on its own;
/// this use case composes it and throws [ValidationException] on invalid input.
class AddExpense {
  const AddExpense(this._repository, this._validate);

  final ExpenseRepository _repository;
  final ValidateExpense _validate;

  Future<void> call(Expense expense) async {
    final result = _validate(
      amount: expense.amount,
      description: expense.description,
      category: expense.category,
      date: expense.date,
    );
    if (!result.isValid) {
      throw ValidationException(result.errors);
    }
    await _repository.addExpense(expense);
  }
}
