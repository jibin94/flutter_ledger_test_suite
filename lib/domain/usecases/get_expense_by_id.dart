import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Fetches a single expense by its id.
class GetExpenseById {
  const GetExpenseById(this._repository);

  final ExpenseRepository _repository;

  Future<Expense?> call(String id) => _repository.getExpenseById(id);
}
