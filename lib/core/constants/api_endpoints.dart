/// Centralized API endpoint URLs and network configuration constants.
class ApiEndpoints {
  ApiEndpoints._();

  // ── Base URLs ─────────────────────────────────────────────
  static const String baseUrl = 'https://invoexpertapi.myeventz.in/';

  // ── Endpoints ─────────────────────────────────────────────
  static const String custidWiseItemList = 'api/item/CustidWiseItemList';
  static const String getStateListPublic = 'api/other/getStateListPublic';
  static const String getCityListPublic = 'api/other/getCityListPublic';
  static const String registerAccount = 'api/ledger/registerAccount';
  static const String loginByAccount = 'api/auth/loginByAccount';
  static const String transactionRegisterList =
      'api/transaction/TransactionRegisterList';
  static const String accountListById = 'api/ledger/accountListById';
  static const String addUpdateTransaction =
      'api/transaction/addUpdateTransaction';

  static String voucherNoAddOn({
    required String companyUkeyId,
    required String branchUkeyId,
    required String finYear,
  }) =>
      'api/transaction/VoucherNoAddOn/SalesOrder/$companyUkeyId/$branchUkeyId/1/$finYear';

  // ── Timeouts ──────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 45);

  // ── Media URL Builders ────────────────────────────────────
  static String itemImageUrl({
    required String custId,
    required String companyUkeyId,
    required String fileName,
  }) =>
      '$baseUrl$custId/$companyUkeyId/ItemMaster/${Uri.encodeComponent(fileName)}';

  static String carouselImageUrl({
    required String custId,
    required String companyUkeyId,
    required String fileName,
  }) =>
      '$baseUrl$custId/$companyUkeyId/MiniStoreSetting/${Uri.encodeComponent(fileName)}';

  static String companyDocumentUrl({
    required String custId,
    required String companyUkeyId,
    required String fileName,
  }) =>
      '$baseUrl$custId/$companyUkeyId/Company/${Uri.encodeComponent(fileName)}';
}
