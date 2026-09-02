import 'package:cloud_firestore/cloud_firestore.dart';

/// uid-scoped Firestore reference helpers.
///
/// Data model: everything a user owns lives under `users/{uid}` as a flat set of
/// sibling subcollections. Security rules grant a user full access to their own
/// `users/{uid}` subtree and nothing else.

typedef Doc = DocumentReference<Map<String, dynamic>>;
typedef Col = CollectionReference<Map<String, dynamic>>;

Doc userDoc(FirebaseFirestore db, String uid) => db.collection('users').doc(uid);

Col _sub(FirebaseFirestore db, String uid, String name) =>
    userDoc(db, uid).collection(name);

Col categoriesRef(FirebaseFirestore db, String uid) =>
    _sub(db, uid, 'categories');

Col transactionsRef(FirebaseFirestore db, String uid) =>
    _sub(db, uid, 'transactions');

Col recurringTemplatesRef(FirebaseFirestore db, String uid) =>
    _sub(db, uid, 'recurringTemplates');

Col savingGoalsRef(FirebaseFirestore db, String uid) =>
    _sub(db, uid, 'savingGoals');

Col goalContributionsRef(FirebaseFirestore db, String uid) =>
    _sub(db, uid, 'goalContributions');

Col nudgeLogRef(FirebaseFirestore db, String uid) => _sub(db, uid, 'nudgeLog');
