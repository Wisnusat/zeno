import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Money formatting extensions on [int].
///
/// All monetary values are stored as integer IDR (1 unit = Rp 1).
/// These extensions format them for display.
extension IntIDR on int {
  /// Full IDR format: `75000` → `Rp 75.000`.
  ///
  /// Uses `intl` with `locale: 'id_ID'`, zero decimal digits.
  String get formatIDR => NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(this);

  /// Abbreviated IDR: `1250000` → `Rp 1,25jt`.
  ///
  /// Uses `jt` suffix for values ≥ 1,000,000.
  /// Falls back to [formatIDR] for smaller values.
  String get abbreviateIDR {
    if (abs() >= AppConstants.abbreviateThreshold) {
      final jt = this / 1000000;
      final formatted = jt.truncateToDouble() == jt
          ? jt.toStringAsFixed(0)
          : jt.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
      return 'Rp ${formatted}jt';
    }
    return formatIDR;
  }

  /// Smart IDR: uses abbreviation for large values, full format for smaller.
  /// This is the default display method for most UI elements.
  String get displayIDR => abbreviateIDR;
}
