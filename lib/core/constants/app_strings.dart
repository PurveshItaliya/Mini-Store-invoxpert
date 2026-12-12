/// Centralized non-localized string constants.
/// User-facing strings visible in the UI should use GetX translation keys (e.g. 'income'.tr).
/// Only use AppStrings for technical/internal string constants.
class AppStrings {
  AppStrings._();

  // ── App ──────────────────────────────────────────────────
  static const String appName = 'MINI STORE';

  // ── Toast & Alert Messages ────────────────────────────
  static const String warning = 'Warning!';
  static const String error = 'Error';
  static const String somethingWentWrong = 'Something Went Wrong';
  static const String congratulations = 'Congratulations!';
  static const String didYouKnow = 'Did you know?';

  // ── Bottom Navigation Tabs ───────────────────────────────
  static const String navHome = 'Home';
  static const String navCategory = 'Category';
  static const String navMyOrder = 'My Order';
  static const String navViewCard = 'View Card';
  static const String navMyProfile = 'My Profile';
}
