import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/routes/app_routes.dart';
import 'package:mini_store_application/screens/splash/splash_controller.dart';
import 'package:url_launcher/url_launcher.dart';

import 'deep_link_config.dart';
import 'deep_link_parser.dart';

/// Global service managing Android App Links / deep links across all app
/// lifecycle states (terminated, background, and foreground/running).
///
/// Updates [StoreService] with the parsed company/product context and routes
/// through [AppRoutes.splash] so [SplashController] performs the
/// `CustidWiseItemList` API call before opening [AppRoutes.main].
class DeepLinkService extends GetxService {
  static DeepLinkService get to => Get.find<DeepLinkService>();

  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _uriSubscription;
  DeepLinkTarget? _pendingTarget;
  String? _initialUriToDeduplicate;
  bool _isAppNavigationReady = false;

  /// Most recently received deep link target.
  final Rxn<DeepLinkTarget> activeTarget = Rxn<DeepLinkTarget>();

  /// Whether a cold-start deep link is queued waiting for navigation.
  bool get hasPendingLink => _pendingTarget != null;

  /// Initializes deep link capture for both cold start and live link streams.
  Future<DeepLinkService> init() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _initialUriToDeduplicate = initialUri.toString();
        final parsed = DeepLinkParser.parse(initialUri);
        if (parsed != null) {
          _pendingTarget = parsed;
          activeTarget.value = parsed;
          if (kDebugMode) {
            debugPrint('[DeepLinkService] Initial link captured: $parsed');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[DeepLinkService] Failed to read initial link: $e');
      }
    }

    _uriSubscription = _appLinks.uriLinkStream.listen(
      _onIncomingUri,
      onError: (Object error) {
        if (kDebugMode) {
          debugPrint('[DeepLinkService] Stream error: $error');
        }
      },
    );

    return this;
  }

  void _onIncomingUri(Uri uri) {
    final uriString = uri.toString();
    if (_initialUriToDeduplicate != null &&
        uriString == _initialUriToDeduplicate) {
      _initialUriToDeduplicate = null;
      return;
    }
    _initialUriToDeduplicate = null;

    if (kDebugMode) {
      debugPrint('[DeepLinkService] Incoming URI: $uriString');
    }

    final parsed = DeepLinkParser.parse(uri);
    if (parsed == null) {
      if (uri.host.toLowerCase() == DeepLinkConfig.ecartHost) {
        if (_isAppNavigationReady) {
          CommonToast.warning(
            title: 'Invalid Store Link',
            message: 'Opening the E-Cart page in your browser instead.',
          );
        }
        unawaited(openExternalUrl(uri));
      }
      return;
    }

    activeTarget.value = parsed;
    if (_isAppNavigationReady) {
      _applyAndNavigateToSplash(parsed);
    } else {
      _pendingTarget = parsed;
    }
  }

  /// Called once the initial screen is mounted and ready for GetX navigation.
  void markNavigationReadyAndConsumePending() {
    _isAppNavigationReady = true;
    final pending = _pendingTarget;
    if (pending != null) {
      _pendingTarget = null;
      _applyAndNavigateToSplash(pending);
    }
  }

  /// Applies a queued deep link into [StoreService] if [SplashController] starts
  /// before [markNavigationReadyAndConsumePending] ran.
  void applyPendingSessionIfNeeded() {
    _isAppNavigationReady = true;
    final pending = _pendingTarget;
    if (pending != null) {
      _pendingTarget = null;
      _writeTargetToStoreService(pending);
    }
  }

  /// Processes a URI manually (e.g. for testing or in-app handling).
  Future<void> handleUri(Uri uri) async {
    final parsed = DeepLinkParser.parse(uri);
    if (parsed == null) {
      CommonToast.warning(
        title: 'Unsupported Link',
        message: 'Could not extract company or product details from link.',
      );
      return;
    }
    activeTarget.value = parsed;
    if (_isAppNavigationReady) {
      _applyAndNavigateToSplash(parsed);
    } else {
      _pendingTarget = parsed;
    }
  }

  void _writeTargetToStoreService(DeepLinkTarget target) {
    StoreService.to.setDeepLinkSession(
      custId: target.custId,
      companyUkeyId: target.companyId,
      finYearValue: target.finyear,
      productId: target.productId,
    );
  }

  void _applyAndNavigateToSplash(DeepLinkTarget target) {
    _writeTargetToStoreService(target);

    if (Get.currentRoute == AppRoutes.splash &&
        Get.isRegistered<SplashController>()) {
      unawaited(Get.find<SplashController>().reloadFromDeepLink());
      return;
    }

    Get.offAllNamed(AppRoutes.splash);
  }

  /// Opens an E-Cart URL or external link in the device's default browser.
  Future<bool> openExternalUrl(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[DeepLinkService] Failed to launch $uri: $e');
      }
      return false;
    }
  }

  /// Opens the Mini Store Google Play Store listing (with web fallback).
  Future<bool> openPlayStore() async {
    final marketUri = Uri.parse(DeepLinkConfig.playStoreMarketUrl);
    if (await openExternalUrl(marketUri)) {
      return true;
    }
    return openExternalUrl(Uri.parse(DeepLinkConfig.playStoreWebUrl));
  }

  @override
  void onClose() {
    _uriSubscription?.cancel();
    super.onClose();
  }
}
