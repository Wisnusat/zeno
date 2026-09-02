import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared Firestore <-> Dart conversion helpers for the model layer.
///
/// Firestore returns numbers as `num` (int or double depending on how the value
/// was last written / by which SDK). Money is always integer IDR here and always
/// well under 2^53, so `.toInt()` is lossless — but never cast with `as int`.
int intOf(Object? v, [int def = 0]) => (v as num?)?.toInt() ?? def;

int? intOrNull(Object? v) => (v as num?)?.toInt();

/// A Firestore [Timestamp] -> local [DateTime], or null.
DateTime? dateOrNull(Object? v) => v is Timestamp ? v.toDate() : null;

/// A Firestore [Timestamp] -> local [DateTime], falling back to [fallback]
/// (used for `createdAt` / `sentAt` style fields that must never be null).
DateTime dateOr(Object? v, DateTime fallback) =>
    v is Timestamp ? v.toDate() : fallback;

/// [DateTime] -> Firestore [Timestamp], preserving null.
Timestamp? tsOrNull(DateTime? d) => d == null ? null : Timestamp.fromDate(d);

Timestamp ts(DateTime d) => Timestamp.fromDate(d);
