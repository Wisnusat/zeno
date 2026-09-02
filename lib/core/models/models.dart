// Firestore data models. One class per `users/{uid}` subcollection, plus the
// user profile doc itself. Field names mirror the old Drift row classes so the
// provider/UI layer is unaffected by the backend swap.
export 'category_model.dart';
export 'goal_contribution_model.dart';
export 'nudge_log_model.dart';
export 'recurring_template_model.dart';
export 'saving_goal_model.dart';
export 'transaction_model.dart';
export 'user_profile_model.dart';
