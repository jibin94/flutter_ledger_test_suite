import 'expense_category.dart';

/// Core business object representing a single expense.
///
/// This is a plain immutable Dart class with no dependency on Flutter,
/// Hive or Provider, which keeps the domain layer trivially unit testable.
class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
    this.paymentMethod = 'UPI',
  });

  final String id;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String note;
  final String paymentMethod;

  Expense copyWith({
    String? id,
    String? description,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
    String? paymentMethod,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense &&
        other.id == id &&
        other.description == description &&
        other.amount == amount &&
        other.category == category &&
        other.date == date &&
        other.note == note &&
        other.paymentMethod == paymentMethod;
  }

  @override
  int get hashCode => Object.hash(
        id,
        description,
        amount,
        category,
        date,
        note,
        paymentMethod,
      );

  @override
  String toString() =>
      'Expense(id: $id, description: $description, amount: $amount, '
      'category: ${category.label}, date: $date)';
}
