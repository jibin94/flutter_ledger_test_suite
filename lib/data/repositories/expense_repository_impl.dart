import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_data_source.dart';
import '../models/expense_model.dart';

/// Concrete [ExpenseRepository] backed by the local Hive data source.
///
/// Translates data-layer [CacheException]s into domain-friendly
/// [CacheFailure]s and maps between [ExpenseModel] and [Expense].
class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._local);

  final ExpenseLocalDataSource _local;

  @override
  Future<List<Expense>> getExpenses() async {
    try {
      final models = await _local.getExpenses();
      return models.map((m) => m.toEntity()).toList();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    try {
      final model = await _local.getExpenseById(id);
      return model?.toEntity();
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> addExpense(Expense expense) async {
    try {
      await _local.addExpense(ExpenseModel.fromEntity(expense));
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    try {
      await _local.updateExpense(ExpenseModel.fromEntity(expense));
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    try {
      await _local.deleteExpense(id);
    } on CacheException catch (e) {
      throw CacheFailure(e.message);
    }
  }
}
