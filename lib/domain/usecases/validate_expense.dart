import '../entities/expense_category.dart';

/// Field-level validation errors keyed by form field name.
class ValidationResult {
  const ValidationResult(this.errors);

  /// Map of field name -> error message. Empty when the input is valid.
  final Map<String, String> errors;

  bool get isValid => errors.isEmpty;

  String? errorFor(String field) => errors[field];
}

/// Thrown by write use cases when validation fails.
class ValidationException implements Exception {
  const ValidationException(this.errors);

  final Map<String, String> errors;

  @override
  String toString() => 'ValidationException(${errors.values.join(', ')})';
}

/// Validates raw expense input independently of any UI or storage.
///
/// Rules:
/// * amount required and greater than 0
/// * description required
/// * category required
/// * date required
class ValidateExpense {
  const ValidateExpense();

  ValidationResult call({
    double? amount,
    String? description,
    ExpenseCategory? category,
    DateTime? date,
  }) {
    final errors = <String, String>{};

    if (amount == null) {
      errors['amount'] = 'Amount is required';
    } else if (amount <= 0) {
      errors['amount'] = 'Amount must be greater than 0';
    }

    if (description == null || description.trim().isEmpty) {
      errors['description'] = 'Description is required';
    }

    if (category == null) {
      errors['category'] = 'Category is required';
    }

    if (date == null) {
      errors['date'] = 'Date is required';
    }

    return ValidationResult(errors);
  }
}
