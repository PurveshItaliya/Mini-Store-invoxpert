/// Centralized API endpoint URLs and network configuration constants.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Base URLs ─────────────────────────────────────────────
  // Change base URL according to your environment (development, staging, production)
  static const String baseUrl = 'https://taxcrmtesting.taxfile.co.in/';

  // ── Timeouts ──────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 45);
}
