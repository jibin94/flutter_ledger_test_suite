/// App-wide constant values (no Flutter dependency).
class AppConstants {
  AppConstants._();

  /// Hive box that stores all expenses.
  static const String expenseBoxName = 'expenses_box';

  /// Hive type id registered for the expense adapter.
  static const int expenseTypeId = 0;

  /// Default display currency symbol.
  static const String currencySymbol = '₹';

  /// Demo user shown on the dashboard and settings.
  static const String userName = 'Aarav Rao';
  static const String userEmail = 'aarav@example.com';

  /// Available payment methods for the details/edit screens.
  static const List<String> paymentMethods = <String>[
    'UPI',
    'Card',
    'Cash',
    'Auto-debit',
  ];

  static const String appName = 'Ledger';
  static const String appVersion = '1.0.0';
}
