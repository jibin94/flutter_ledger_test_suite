import '../constants/app_constants.dart';

/// Formats amounts using the Indian numbering system (e.g. ₹1,20,450).
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Returns e.g. `₹12,450` or `₹1,250.50`.
  static String format(num amount, {String symbol = AppConstants.currencySymbol}) {
    final isNegative = amount < 0;
    final abs = amount.abs();

    // Split whole / fractional. Only show decimals when they are non-zero.
    final whole = abs.truncate();
    final fraction = abs - whole;

    final grouped = _groupIndian(whole);
    final decimals =
        fraction > 0 ? '.${(fraction * 100).round().toString().padLeft(2, '0')}' : '';

    return '${isNegative ? '-' : ''}$symbol$grouped$decimals';
  }

  /// Groups an integer with the Indian thousands/lakh separators.
  static String _groupIndian(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;

    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);

    // Build the "rest" part in groups of two, from the right.
    final restGrouped = <String>[];
    while (rest.length > 2) {
      restGrouped.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) restGrouped.insert(0, rest);

    return '${restGrouped.join(',')},$last3';
  }
}
