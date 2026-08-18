import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/repositories/expense_repository.dart';

/// In-memory [ExpenseRepository] used to unit test use cases without Hive.
///
/// Records every call so tests can assert exactly what was passed through,
/// and can be made to throw via [failure] to verify error passthrough.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([List<Expense> seed = const []])
      : _items = List.of(seed);

  final List<Expense> _items;

  /// When set, every method throws this instead of executing.
  Object? failure;

  final List<Expense> addedCalls = [];
  final List<Expense> updatedCalls = [];
  final List<String> deletedCalls = [];
  final List<String> getByIdCalls = [];
  int getExpensesCallCount = 0;

  void _maybeThrow() {
    final f = failure;
    if (f != null) throw f;
  }

  @override
  Future<List<Expense>> getExpenses() async {
    _maybeThrow();
    getExpensesCallCount++;
    return List.of(_items);
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    _maybeThrow();
    getByIdCalls.add(id);
    for (final e in _items) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<void> addExpense(Expense expense) async {
    _maybeThrow();
    addedCalls.add(expense);
    _items.add(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    _maybeThrow();
    updatedCalls.add(expense);
    final index = _items.indexWhere((e) => e.id == expense.id);
    if (index != -1) _items[index] = expense;
  }

  @override
  Future<void> deleteExpense(String id) async {
    _maybeThrow();
    deletedCalls.add(id);
    _items.removeWhere((e) => e.id == id);
  }
}
