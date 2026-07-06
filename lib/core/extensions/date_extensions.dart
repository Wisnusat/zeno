import 'package:intl/intl.dart';

/// Date helper extensions for financial calculations.
///
/// All date math follows the feature spec conventions:
/// - "This month" = calendar month of the device's local date.
/// - "Days remaining" = (last_day − today).days + 1 (today counts as 1).
extension DateTimeFinance on DateTime {
  /// First day of this DateTime's month (midnight local).
  DateTime get firstDayOfMonth => DateTime(year, month);

  /// Last day of this DateTime's month (midnight local).
  DateTime get lastDayOfMonth => DateTime(year, month + 1, 0);

  /// Number of days remaining in the month, counting today as 1.
  ///
  /// Guaranteed ≥ 1 (today always counts).
  /// On the last day of the month → returns 1.
  int get daysRemaining {
    final remaining = lastDayOfMonth.day - day + 1;
    return remaining.clamp(1, 31);
  }

  /// Days elapsed in the current month, counting today as 1.
  int get daysElapsed => day;

  /// Total days in this DateTime's month.
  int get daysInMonth => lastDayOfMonth.day;

  /// Whether this DateTime is in the same calendar month as [other].
  bool isSameMonth(DateTime other) =>
      year == other.year && month == other.month;

  /// Whether this DateTime is today (local).
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Human-readable month label: "Jun 2025".
  String get monthLabel => DateFormat('MMM yyyy', 'id_ID').format(this);

  /// Full month label: "Juni 2025".
  String get monthLabelFull => DateFormat('MMMM yyyy', 'id_ID').format(this);

  /// Short date for transaction rows: "28 Jun".
  String get shortDate => DateFormat('d MMM', 'id_ID').format(this);

  /// "Today, 28 Jun" or "28 Jun" if not today.
  String get transactionDateLabel =>
      isToday ? 'Today, $shortDate' : shortDate;

  /// Compact relative time, e.g. "just now", "5m ago", "3h ago", "2d ago".
  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  /// The previous calendar month.
  DateTime get previousMonth => DateTime(year, month - 1);

  /// The next calendar month.
  DateTime get nextMonth => DateTime(year, month + 1);
}
