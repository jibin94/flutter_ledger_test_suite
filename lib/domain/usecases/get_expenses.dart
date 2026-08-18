import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Fetches every stored expense (newest first).
class GetExpenses {
  const GetExpenses(this._repository);

  final ExpenseRepository _repository;

  Future<List<Expense>> call() => _repository.getExpenses();
}
