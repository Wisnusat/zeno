/// String utility extensions.
extension StringUtils on String {
  /// Trim whitespace, return `null` if the result is empty.
  ///
  /// Used for note fields: `"  "` → `null`, `"Makan siang"` → `"Makan siang"`.
  /// Ensures we store `null` not `""` for empty notes (per feature spec §3).
  String? get trimToNull {
    final trimmed = trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Truncate to [max] characters, adding ellipsis if needed.
  String truncate(int max) =>
      length <= max ? this : '${substring(0, max - 1)}…';
}

/// Extension on nullable String for safe trimming.
extension NullableStringUtils on String? {
  /// Trim to null, handling null input.
  String? get trimToNull => this?.trimToNull;
}
