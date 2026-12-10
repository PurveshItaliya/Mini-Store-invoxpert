import 'package:flutter_test/flutter_test.dart';
import 'package:mini_store_application/core/deep_link/deep_link_parser.dart';

void main() {
  group('DeepLinkParser.parse', () {
    test('parses company store URL with custId and companyId', () {
      final uri = Uri.parse(
        'https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176',
      );

      final result = DeepLinkParser.parse(uri);

      expect(result, isNotNull);
      expect(result!.custId, 'T7U457');
      expect(result.companyId, 'Hw2-gkcEZf45-r81-1769671542176');
      expect(result.productId, isNull);
      expect(result.hasProduct, isFalse);
    });

    test('parses product URL with third path segment', () {
      final uri = Uri.parse(
        'https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176/ITEM-9988/',
      );

      final result = DeepLinkParser.parse(uri);

      expect(result, isNotNull);
      expect(result!.custId, 'T7U457');
      expect(result.companyId, 'Hw2-gkcEZf45-r81-1769671542176');
      expect(result.productId, 'ITEM-9988');
      expect(result.hasProduct, isTrue);
    });

    test('parses product URL with query parameter and finyear', () {
      final uri = Uri.parse(
        'https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176?productId=PROD-42&Finyear=2026-2027',
      );

      final result = DeepLinkParser.parse(uri);

      expect(result, isNotNull);
      expect(result!.custId, 'T7U457');
      expect(result.companyId, 'Hw2-gkcEZf45-r81-1769671542176');
      expect(result.productId, 'PROD-42');
      expect(result.finyear, '2026-2027');
      expect(result.hasProduct, isTrue);
    });

    test('parses query-only identifiers under /e-cart', () {
      final uri = Uri.parse(
        'https://invoxpert.myeventz.in/e-cart?CustId=T7U457&CompanyUkeyID=COMP1&ItemUkeyID=ITEM1',
      );

      final result = DeepLinkParser.parse(uri);

      expect(result, isNotNull);
      expect(result!.custId, 'T7U457');
      expect(result.companyId, 'COMP1');
      expect(result.productId, 'ITEM1');
    });

    test('returns null for wrong host or non e-cart path', () {
      expect(
        DeepLinkParser.parse(
          Uri.parse('https://example.com/e-cart/T7U457/COMP1'),
        ),
        isNull,
      );
      expect(
        DeepLinkParser.parse(
          Uri.parse('https://invoxpert.myeventz.in/other/T7U457/COMP1'),
        ),
        isNull,
      );
      expect(
        DeepLinkParser.parse(
          Uri.parse('https://invoxpert.myeventz.in/e-cart/T7U457'),
        ),
        isNull,
      );
    });
  });

  group('DeepLinkParser.buildWebUri', () {
    test('builds canonical store and product URLs', () {
      final storeUri = DeepLinkParser.buildWebUri(
        custId: 'T7U457',
        companyId: 'Hw2-gkcEZf45-r81-1769671542176',
      );
      expect(
        storeUri.toString(),
        'https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176',
      );

      final productUri = DeepLinkParser.buildWebUri(
        custId: 'T7U457',
        companyId: 'Hw2-gkcEZf45-r81-1769671542176',
        productId: 'ITEM-1',
      );
      expect(
        productUri.toString(),
        'https://invoxpert.myeventz.in/e-cart/T7U457/Hw2-gkcEZf45-r81-1769671542176/ITEM-1',
      );
    });
  });
}
