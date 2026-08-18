import 'package:flutter/foundation.dart';

import '../../core/di/injection_container.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/usecases/validate_expense.dart';

/// High-level UI states the screens react to.
enum ViewState { initial, loading, loaded, error }

/// A single row in the dashboard's category breakdown.
class CategoryStat {
  const CategoryStat({
    required this.category,
    required this.total,
    required this.shareOfTotal,
    required this.fractionOfMax,
  });

  final ExpenseCategory category;

  /// Amount spent in this category.
  final double total;

  /// Share of the grand total (0.0–1.0) — the semantic "category percentage".
  final double shareOfTotal;

  /// Size relative to the largest category (0.0–1.0) — used for the bar width.
  final double fractionOfMax;
}

/// One slice of the Insights donut/legend: either a category (month view) or
/// a calendar month (year view) — never both.
class InsightSegment {
  const InsightSegment({
    required this.label,
    required this.amount,
    required this.share,
    this.category,
    this.month,
  });

  final String label;
  final double amount;

  /// Share of the period total (0.0–1.0).
  final double share;

  final ExpenseCategory? category;

  /// 1-12 when this segment represents a calendar month, else null.
  final int? month;
}

/// Aggregated data for the Insights screen for a given year (+ optional month).
class InsightsData {
  const InsightsData({
    required this.periodTotal,
    required this.monthlyAverage,
    required this.segments,
    required this.topLabel,
    required this.topName,
    required this.isYearView,
  });

  final double periodTotal;
  final double monthlyAverage;
  final List<InsightSegment> segments;

  /// "Top category" (month view) or "Highest month" (year view).
  final String topLabel;
  final String topName;
  final bool isYearView;

  bool get hasData => segments.isNotEmpty && periodTotal > 0;
}

/// Presentation-layer state holder. Talks only to use cases — never to Hive,
/// the repository implementation, or the data source directly.
class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider(this._useCases);

  final ExpenseUseCases _useCases;

  ViewState _state = ViewState.initial;
  List<Expense> _all = const [];
  String _query = '';
  ExpenseCategory? _filter; // null == "All"
  String? _errorMessage;

  // ---- Read-only UI state ---------------------------------------------------

  ViewState get state => _state;
  bool get isLoading => _state == ViewState.loading;
  bool get hasError => _state == ViewState.error;
  String? get errorMessage => _errorMessage;

  List<Expense> get allExpenses => List.unmodifiable(_all);
  String get query => _query;
  ExpenseCategory? get activeFilter => _filter;

  /// Expenses after applying the active category filter and search query,
  /// computed through the domain use cases (no filtering logic in widgets).
  List<Expense> get visibleExpenses {
    final byCategory = _useCases.filterByCategory(_all, _filter);
    return _useCases.searchExpenses(byCategory, _query);
  }

  bool get hasVisibleResults => visibleExpenses.isNotEmpty;

  // ---- Dashboard aggregates (delegated to calculation use cases) ------------

  double get totalSpent => _useCases.calculateTotal(_all);
  double get todaySpent => _useCases.calculateToday(_all);
  double get monthlySpent => _useCases.calculateMonthly(_all);
  int get transactionCount => _all.length;

  List<Expense> get recentTransactions => _all.take(4).toList();

  /// Category breakdown for the dashboard, largest first, zero-spend removed.
  List<CategoryStat> get categoryBreakdown {
    final totals = {
      for (final c in ExpenseCategory.values)
        c: _useCases.calculateCategoryTotal(_all, c),
    };
    final maxTotal = totals.values.fold<double>(0, (m, v) => v > m ? v : m);

    final stats = ExpenseCategory.values
        .where((c) => totals[c]! > 0)
        .map((c) => CategoryStat(
              category: c,
              total: totals[c]!,
              shareOfTotal: _useCases.calculateCategoryPercentage(_all, c),
              fractionOfMax: maxTotal > 0 ? totals[c]! / maxTotal : 0,
            ))
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    return stats;
  }

  /// Builds the Insights breakdown for [year], optionally narrowed to a
  /// single [month] (1-12). A `null` month aggregates the whole year by
  /// calendar month instead of by category.
  InsightsData insightsFor({required int year, int? month}) {
    final periodExpenses = _useCases.filterByPeriod(_all, year: year, month: month);
    final periodTotal = _useCases.calculateTotal(periodExpenses);

    final yearExpenses = _useCases.filterByPeriod(_all, year: year);
    final yearTotal = _useCases.calculateTotal(yearExpenses);
    final monthlyAverage = yearTotal / 12;

    if (month != null) {
      final segments = ExpenseCategory.values
          .map((c) => InsightSegment(
                label: c.label,
                amount: _useCases.calculateCategoryTotal(periodExpenses, c),
                share: _useCases.calculateCategoryPercentage(periodExpenses, c),
                category: c,
              ))
          .where((s) => s.amount > 0)
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      return InsightsData(
        periodTotal: periodTotal,
        monthlyAverage: monthlyAverage,
        segments: segments,
        topLabel: 'Top category',
        topName: segments.isEmpty ? '—' : segments.first.label,
        isYearView: false,
      );
    }

    final segments = List.generate(12, (i) {
      final m = i + 1;
      final monthTotal = _useCases.calculateTotal(
        _useCases.filterByPeriod(_all, year: year, month: m),
      );
      return InsightSegment(
        label: DateFormatter.monthAbbrev(m),
        amount: monthTotal,
        share: yearTotal > 0 ? monthTotal / yearTotal : 0,
        month: m,
      );
    }).where((s) => s.amount > 0).toList();

    final top = segments.isEmpty
        ? null
        : segments.reduce((a, b) => b.amount > a.amount ? b : a);

    return InsightsData(
      periodTotal: periodTotal,
      monthlyAverage: monthlyAverage,
      segments: segments,
      topLabel: 'Highest month',
      topName: top?.label ?? '—',
      isYearView: true,
    );
  }

  // ---- Commands -------------------------------------------------------------

  /// Loads all expenses from storage into memory.
  Future<void> loadExpenses() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _all = await _useCases.getExpenses();
      _state = ViewState.loaded;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Could not load expenses. Please try again.';
    }
    notifyListeners();
  }

  /// Re-reads data from storage (used after writes).
  Future<void> refresh() => loadExpenses();

  /// Validates and persists a new expense.
  ///
  /// Returns a [ValidationResult]; when [ValidationResult.isValid] is true the
  /// expense was saved and the list refreshed.
  Future<ValidationResult> addExpense({
    required double? amount,
    required String description,
    required ExpenseCategory? category,
    required DateTime? date,
    String note = '',
    String paymentMethod = 'UPI',
  }) async {
    final validation = _useCases.validateExpense(
      amount: amount,
      description: description,
      category: category,
      date: date,
    );
    if (!validation.isValid) return validation;

    final expense = Expense(
      id: _newId(),
      description: description.trim(),
      amount: amount!,
      category: category!,
      date: date!,
      note: note.trim(),
      paymentMethod: paymentMethod,
    );

    try {
      await _useCases.addExpense(expense);
      await refresh();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Could not save the expense.';
      notifyListeners();
    }
    return validation;
  }

  /// Validates and persists changes to an existing expense.
  Future<ValidationResult> updateExpense({
    required String id,
    required double? amount,
    required String description,
    required ExpenseCategory? category,
    required DateTime? date,
    String note = '',
    String paymentMethod = 'UPI',
  }) async {
    final validation = _useCases.validateExpense(
      amount: amount,
      description: description,
      category: category,
      date: date,
    );
    if (!validation.isValid) return validation;

    final expense = Expense(
      id: id,
      description: description.trim(),
      amount: amount!,
      category: category!,
      date: date!,
      note: note.trim(),
      paymentMethod: paymentMethod,
    );

    try {
      await _useCases.updateExpense(expense);
      await refresh();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Could not update the expense.';
      notifyListeners();
    }
    return validation;
  }

  /// Deletes an expense by id and refreshes.
  Future<void> deleteExpense(String id) async {
    try {
      await _useCases.deleteExpense(id);
      await refresh();
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Could not delete the expense.';
      notifyListeners();
    }
  }

  /// Looks up an expense currently held in memory.
  Expense? expenseById(String id) {
    for (final e in _all) {
      if (e.id == id) return e;
    }
    return null;
  }

  // ---- Search & filter (UI intent only; logic lives in use cases) -----------

  void searchExpenses(String query) {
    _query = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_query.isEmpty) return;
    _query = '';
    notifyListeners();
  }

  void filterByCategory(ExpenseCategory? category) {
    _filter = category;
    notifyListeners();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
