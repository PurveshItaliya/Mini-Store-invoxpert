/// Centralized deep link and Play Store fallback constants for MINI STORE.
class DeepLinkConfig {
  DeepLinkConfig._();

  /// E-Cart web domain verified via Android App Links.
  static const String ecartHost = 'invoxpert.myeventz.in';

  /// Base path prefix for all E-Cart store and product links.
  static const String ecartPathPrefix = '/e-cart';

  /// Full HTTPS base URL for E-Cart storefront links.
  static const String ecartBaseUrl = 'https://$ecartHost$ecartPathPrefix';

  /// Android application ID / package name (must match `android/app/build.gradle.kts`).
  static const String androidPackageName = 'com.mini_store_new_app';

  /// Google Play Store fallback URLs when the app is not installed.
  static const String playStoreWebUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageName';
  static const String playStoreMarketUrl =
      'market://details?id=$androidPackageName';

  /// Default storefront identifiers used when opening the app normally
  /// without a deep link.
  static const String defaultCustId = 'T7U457';
  static const String defaultCompanyUkeyId = 'Hw2-gkcEZf45-r81-1769671542176';
  static const String defaultFinyear = '2026-2027';
}
