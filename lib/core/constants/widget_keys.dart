import 'package:flutter/widgets.dart';

/// Stable [Key]s for the widgets exercised by widget / integration tests.
///
/// Only controls that tests need to locate deterministically get a key —
/// not every widget in the tree.
class WidgetKeys {
  WidgetKeys._();

  // Navigation
  static const addExpenseFab = Key('add_expense_fab');
  static const navHome = Key('nav_home');
  static const navExpenses = Key('nav_expenses');
  static const navInsights = Key('nav_insights');

  // Dashboard
  static const dashboardList = Key('dashboard_list');

  // Add / edit form
  static const addEditForm = Key('add_edit_form');
  static const amountField = Key('amount_field');
  static const descriptionField = Key('description_field');
  static const categoryDropdown = Key('category_dropdown');
  static const dateField = Key('date_field');
  static const noteField = Key('note_field');
  static const saveExpenseButton = Key('save_expense_button');

  // Expenses list & search
  static const expenseList = Key('expense_list');
  static const searchExpenseField = Key('search_expense_field');

  // Details actions
  static const editExpenseButton = Key('edit_expense_button');
  static const deleteExpenseButton = Key('delete_expense_button');
  static const confirmDeleteButton = Key('confirm_delete_button');

  /// Per-item key builder for locating a specific row in the list.
  static Key expenseTile(String id) => Key('expense_tile_$id');

  /// Per-chip key builder for category filters.
  static Key filterChip(String label) => Key('filter_chip_$label');

  /// Per-chip key builders for the Insights year/month period selectors.
  static Key insightsYearChip(int year) => Key('insights_year_chip_$year');
  static Key insightsMonthChip(String label) =>
      Key('insights_month_chip_$label');
}
