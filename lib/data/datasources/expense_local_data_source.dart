import 'package:hive/hive.dart';

import '../../core/errors/exceptions.dart';
import '../models/expense_model.dart';
import 'sample_expenses.dart';

/// Owns every Hive interaction. Nothing above this class touches Hive directly.
abstract class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> getExpenses();
  Future<ExpenseModel?> getExpenseById(String id);
  Future<void> addExpense(ExpenseModel model);
  Future<void> updateExpense(ExpenseModel model);
  Future<void> deleteExpense(String id);

  /// Seeds the box with sample data only when it is empty (first launch).
  Future<void> seedIfEmpty();
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  ExpenseLocalDataSourceImpl(this._box);

  /// The box is keyed by the expense id for O(1) lookup/update/delete.
  final Box<ExpenseModel> _box;

  @override
  Future<List<ExpenseModel>> getExpenses() async {
    try {
      final items = _box.values.toList();
      // Newest first.
      items.sort((a, b) => b.dateMillis.compareTo(a.dateMillis));
      return items;
    } catch (e) {
      throw CacheException('Failed to read expenses: $e');
    }
  }

  @override
  Future<ExpenseModel?> getExpenseById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw CacheException('Failed to read expense $id: $e');
    }
  }

  @override
  Future<void> addExpense(ExpenseModel model) async {
    try {
      await _box.put(model.id, model);
    } catch (e) {
      throw CacheException('Failed to add expense: $e');
    }
  }

  @override
  Future<void> updateExpense(ExpenseModel model) async {
    try {
      await _box.put(model.id, model);
    } catch (e) {
      throw CacheException('Failed to update expense: $e');
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException('Failed to delete expense $id: $e');
    }
  }

  @override
  Future<void> seedIfEmpty() async {
    try {
      if (_box.isNotEmpty) return;
      final entries = {
        for (final m in SampleExpenses.models()) m.id: m,
      };
      await _box.putAll(entries);
    } catch (e) {
      throw CacheException('Failed to seed sample data: $e');
    }
  }
}
