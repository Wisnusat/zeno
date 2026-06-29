import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats a numeric text field with Indonesian thousands separators as the
/// user types (e.g. `12000000` → `12.000.000`). Strip with
/// `int.parse(text.replaceAll(RegExp(r'[^0-9]'), ''))`.
class ThousandsInputFormatter extends TextInputFormatter {
  ThousandsInputFormatter({this.maxValue});

  /// Optional hard cap on the parsed value.
  final int? maxValue;

  final NumberFormat _fmt = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    var value = int.parse(digits);
    if (maxValue != null && value > maxValue!) value = maxValue!;

    final formatted = _fmt.format(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
