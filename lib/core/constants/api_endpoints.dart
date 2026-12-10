/// Centralized API endpoint URLs and network configuration constants.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Base URLs ─────────────────────────────────────────────
  static const String baseUrl = 'https://invoexpertapi.myeventz.in/';

  // ── Endpoints ─────────────────────────────────────────────
  static const String custidWiseItemList = 'api/item/CustidWiseItemList';

  // ── Timeouts ──────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 45);

  

}
