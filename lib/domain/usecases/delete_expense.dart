import '../repositories/expense_repository.dart';

/// Deletes an expense by id.
class DeleteExpense {
  const DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  Future<void> call(String id) => _repository.deleteExpense(id);
}
