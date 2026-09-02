import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// The signed-in user's profile. Lives at `users/{uid}` (doc id = Auth uid).
class UserProfileModel {
  const UserProfileModel({
    required this.id,
    this.displayName,
    this.paydayDay = 1,
    this.dailyFloorIdr = 50000,
    this.monthlyIncomeIdr = 0,
    this.currencyLocale = 'id_ID',
    this.timezone = 'Asia/Jakarta',
    this.fcmToken,
    this.onboardingDone = false,
    this.categoriesSeeded = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? displayName;
  final int paydayDay;
  final int dailyFloorIdr;
  final int monthlyIncomeIdr;
  final String currencyLocale;
  final String timezone;
  final String? fcmToken;
  final bool onboardingDone;
  final bool categoriesSeeded;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserProfileModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return UserProfileModel(
      id: doc.id,
      displayName: d['displayName'] as String?,
      paydayDay: intOf(d['paydayDay'], 1),
      dailyFloorIdr: intOf(d['dailyFloorIdr'], 50000),
      monthlyIncomeIdr: intOf(d['monthlyIncomeIdr']),
      currencyLocale: (d['currencyLocale'] as String?) ?? 'id_ID',
      timezone: (d['timezone'] as String?) ?? 'Asia/Jakarta',
      fcmToken: d['fcmToken'] as String?,
      onboardingDone: (d['onboardingDone'] as bool?) ?? false,
      categoriesSeeded: (d['categoriesSeeded'] as bool?) ?? false,
      createdAt: dateOr(d['createdAt'], now),
      updatedAt: dateOr(d['updatedAt'], now),
    );
  }

  /// Full document body used when first creating the profile.
  Map<String, dynamic> toMap() => {
        'displayName': displayName,
        'paydayDay': paydayDay,
        'dailyFloorIdr': dailyFloorIdr,
        'monthlyIncomeIdr': monthlyIncomeIdr,
        'currencyLocale': currencyLocale,
        'timezone': timezone,
        'fcmToken': fcmToken,
        'onboardingDone': onboardingDone,
        'categoriesSeeded': categoriesSeeded,
        'createdAt': ts(createdAt),
        'updatedAt': ts(updatedAt),
      };
}
