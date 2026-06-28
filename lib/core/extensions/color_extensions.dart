import 'package:flutter/painting.dart';

/// Parsing helpers for the `#RRGGBB` color strings stored on categories.
extension HexColor on String {
  /// Parse a `#RRGGBB` (or `RRGGBB`) hex string into a [Color].
  ///
  /// Falls back to a neutral grey if the string is malformed.
  Color toColor() {
    var hex = trim().replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    final value = int.tryParse(hex, radix: 16);
    return value == null ? const Color(0xFF888780) : Color(value);
  }
}
