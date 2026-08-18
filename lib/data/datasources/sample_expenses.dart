import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../models/expense_model.dart';

/// First-launch seed data, mirroring the Ledger design reference.
///
/// Dates are generated relative to [now] so the dashboard's "Today" figure is
/// always meaningful regardless of when the app is first opened.
class SampleExpenses {
  SampleExpenses._();

  static List<ExpenseModel> models({DateTime? now}) {
    final today = now ?? DateTime.now();
    DateTime day(int ago) =>
        DateTime(today.year, today.month, today.day).subtract(Duration(days: ago));

    final seed = <Expense>[
      Expense(
        id: 'seed-1',
        description: 'Lunch',
        amount: 250,
        category: ExpenseCategory.food,
        date: day(0),
        note: 'Team lunch at the cafe downstairs',
        paymentMethod: 'UPI',
      ),
      Expense(
        id: 'seed-2',
        description: 'Uber Ride',
        amount: 420,
        category: ExpenseCategory.travel,
        date: day(0),
        note: 'Airport drop',
        paymentMethod: 'Card',
      ),
      Expense(
        id: 'seed-3',
        description: 'Groceries',
        amount: 1200,
        category: ExpenseCategory.shopping,
        date: day(1),
        note: 'Weekly run',
        paymentMethod: 'Card',
      ),
      Expense(
        id: 'seed-4',
        description: 'Electricity Bill',
        amount: 1850,
        category: ExpenseCategory.bills,
        date: day(2),
        note: 'July cycle',
        paymentMethod: 'Auto-debit',
      ),
      Expense(
        id: 'seed-5',
        description: 'Coffee',
        amount: 180,
        category: ExpenseCategory.food,
        date: day(3),
        note: '',
        paymentMethod: 'UPI',
      ),
      Expense(
        id: 'seed-6',
        description: 'Metro Card Top-up',
        amount: 500,
        category: ExpenseCategory.travel,
        date: day(4),
        note: '',
        paymentMethod: 'UPI',
      ),
      Expense(
        id: 'seed-7',
        description: 'Sneakers',
        amount: 900,
        category: ExpenseCategory.shopping,
        date: day(5),
        note: 'Sale price',
        paymentMethod: 'Card',
      ),
      Expense(
        id: 'seed-8',
        description: 'Movie',
        amount: 500,
        category: ExpenseCategory.other,
        date: day(6),
        note: 'Weekend show',
        paymentMethod: 'Card',
      ),
    ];

    return seed.map(ExpenseModel.fromEntity).toList();
  }
}
