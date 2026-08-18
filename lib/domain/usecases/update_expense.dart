import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import 'validate_expense.dart';

/// Updates an existing expense after validating it.
class UpdateExpense {
  const UpdateExpense(this._repository, this._validate);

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
    await _repository.updateExpense(expense);
  }
}
