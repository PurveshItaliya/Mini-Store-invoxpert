import 'deep_link_config.dart';

/// Parsed deep link payload extracted from an E-Cart URL.
class DeepLinkTarget {
  final Uri rawUri;
  final String custId;
  final String companyId;
  final String? productId;
  final String? finyear;

  const DeepLinkTarget({
    required this.rawUri,
    required this.custId,
    required this.companyId,
    this.productId,
    this.finyear,
  });

  /// Whether this deep link targets a specific product details screen.
  bool get hasProduct => productId != null && productId!.trim().isNotEmpty;

  /// Canonical E-Cart website URL for browser fallback or sharing.
  Uri get webFallbackUri => DeepLinkParser.buildWebUri(
    custId: custId,
    companyId: companyId,
    productId: productId,
  );

  @override
  String toString() =>
      'DeepLinkTarget(custId: $custId, companyId: $companyId, productId: $productId, finyear: $finyear)';
}

/// Parses and builds E-Cart deep link URLs.
///
/// Supported URL shapes:
/// - Store / Company link:
///   `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}`
/// - Product details link (path segment):
///   `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}/{ProductId}`
/// - Product details link (query parameter):
///   `https://invoxpert.myeventz.in/e-cart/{CustId}/{CompanyUkeyID}?productId={ProductId}`
class DeepLinkParser {
  DeepLinkParser._();

  /// Parses [uri] into a [DeepLinkTarget], or returns `null` if the URI does
  /// not match the E-Cart host, path prefix, or required identifiers.
  static DeepLinkTarget? parse(Uri? uri) {
    if (uri == null) return null;

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') return null;

    if (uri.host.toLowerCase() != DeepLinkConfig.ecartHost) return null;

    final segments = uri.pathSegments
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (segments.isEmpty || segments.first.toLowerCase() != 'e-cart') {
      return null;
    }

    final routeSegments = segments.sublist(1);
    final query = uri.queryParameters;

    final custIdQuery = _firstNonEmpty(query, const [
      'custId',
      'CustId',
      'cust_id',
    ]);
    final companyIdQuery = _firstNonEmpty(query, const [
      'companyId',
      'CompanyUkeyID',
      'companyUkeyId',
      'CompanyUkeyId',
      'company_id',
    ]);
    final productIdQuery = _firstNonEmpty(query, const [
      'productId',
      'product_id',
      'itemId',
      'ItemUkeyID',
      'itemUkeyId',
      'item_id',
      'id',
    ]);
    final finyear = _firstNonEmpty(query, const ['finyear', 'Finyear']);

    String? custId;
    String? companyId;
    String? productId = productIdQuery;

    if (routeSegments.length >= 3) {
      custId = routeSegments[0];
      companyId = routeSegments[1];
      productId = productId ?? routeSegments[2];
    } else if (routeSegments.length == 2) {
      custId = routeSegments[0];
      companyId = routeSegments[1];
    } else if (routeSegments.length == 1) {
      if (companyIdQuery != null) {
        custId = routeSegments[0];
        companyId = companyIdQuery;
      } else if (custIdQuery != null) {
        custId = custIdQuery;
        companyId = routeSegments[0];
      }
    } else {
      custId = custIdQuery;
      companyId = companyIdQuery;
    }

    if (custId == null ||
        custId.isEmpty ||
        companyId == null ||
        companyId.isEmpty) {
      return null;
    }

    return DeepLinkTarget(
      rawUri: uri,
      custId: custId,
      companyId: companyId,
      productId: productId?.isNotEmpty == true ? productId : null,
      finyear: finyear,
    );
  }

  /// Builds the canonical E-Cart HTTPS URL for a store or product.
  static Uri buildWebUri({
    required String custId,
    required String companyId,
    String? productId,
  }) {
    final segments = <String>[
      'e-cart',
      custId,
      companyId,
      if (productId != null && productId.trim().isNotEmpty) productId.trim(),
    ];
    return Uri(
      scheme: 'https',
      host: DeepLinkConfig.ecartHost,
      pathSegments: segments,
    );
  }

  static String? _firstNonEmpty(
    Map<String, String> query,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = query[key]?.trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    // Fallback case-insensitive lookup.
    final lowerKeys = keys.map((k) => k.toLowerCase()).toSet();
    for (final entry in query.entries) {
      if (lowerKeys.contains(entry.key.toLowerCase())) {
        final value = entry.value.trim();
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }
}
