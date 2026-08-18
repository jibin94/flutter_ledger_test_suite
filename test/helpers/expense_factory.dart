import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/domain/entities/expense_category.dart';

/// Terse builder for [Expense] fixtures, with sensible defaults so tests only
/// spell out the fields that matter to them.
Expense buildExpense({
  String id = 'e1',
  String description = 'Lunch',
  double amount = 100,
  ExpenseCategory category = ExpenseCategory.food,
  DateTime? date,
  String note = '',
  String paymentMethod = 'UPI',
}) {
  return Expense(
    id: id,
    description: description,
    amount: amount,
    category: category,
    date: date ?? DateTime(2026, 8, 15),
    note: note,
    paymentMethod: paymentMethod,
  );
}
