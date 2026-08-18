/// Lightweight date helpers (no intl dependency) used across the UI.
class DateFormatter {
  DateFormatter._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _fullMonths = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  /// `12 Aug` style short date.
  static String shortDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]}';

  /// `12 Aug 2026` style medium date.
  static String mediumDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// `August 2026` style month label used in the header.
  static String monthLabel(DateTime date) =>
      '${_fullMonths[date.month - 1]} ${date.year}';

  /// `Aug` abbreviation for a 1-12 [month] number.
  static String monthAbbrev(int month) => _months[month - 1];

  /// `August` full name for a 1-12 [month] number.
  static String fullMonthName(int month) => _fullMonths[month - 1];

  /// Relative label used in lists: `Today`, `Yesterday`, else `12 Aug`.
  static String relativeLabel(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final refDay = DateTime(ref.year, ref.month, ref.day);
    final thatDay = DateTime(date.year, date.month, date.day);
    final diff = refDay.difference(thatDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return shortDate(date);
  }

  /// `2026-08-15` ISO day string (for the native date picker field).
  static String isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Time-of-day greeting for the dashboard.
  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}
