import 'dart:async';

import 'package:get/get.dart';
import 'package:mini_store_application/core/deep_link/deep_link_service.dart';

/// Manages the active tab index and shared navigation state for [MainScreen].
class MainController extends GetxController {
  /// Currently selected bottom navigation tab index.
  ///
  /// 0: Home, 1: View Card, 2: My Profile.
  final RxInt currentIndex = 0.obs;

  /// Reactive badge count displayed on the View Card tab when > 0.
  final RxInt cardItemCount = 0.obs;

  /// Reactive total cart amount displayed in the bottom bar cart pill.
  final RxInt cardTotalAmount = 0.obs;

  /// Whether the floating bottom bar is collapsed into a compact circle while scrolling.
  final RxBool isBarCollapsed = false.obs;

  static const double _collapseScrollThreshold = 120.0;
  static const Duration _expandDelay = Duration(milliseconds: 500);

  Timer? _expandTimer;
  double _accumulatedScrollDelta = 0.0;

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<DeepLinkService>()) {
      DeepLinkService.to.markNavigationReadyAndConsumePending();
    }
  }

  /// Switches the active tab if [index] is valid and differs from current.
  void changeTab(int index) {
    if (index < 0 || index > 2 || index == currentIndex.value) return;
    currentIndex.value = index;
    expandBar();
  }

  /// Accumulates vertical scroll distance; collapses the bottom bar after a
  /// sustained scroll and schedules auto-expand after 0.5 seconds of inactivity.
  void onVerticalScroll(double scrollDelta) {
    final absDelta = scrollDelta.abs();
    if (absDelta <= 0.5) return;

    if (!isBarCollapsed.value) {
      _accumulatedScrollDelta += absDelta;
      if (_accumulatedScrollDelta >= _collapseScrollThreshold) {
        isBarCollapsed.value = true;
      }
    }

    _expandTimer?.cancel();
    _expandTimer = Timer(_expandDelay, () {
      _accumulatedScrollDelta = 0.0;
      isBarCollapsed.value = false;
    });
  }

  /// Immediately expands the bottom bar to show all items.
  void expandBar() {
    _expandTimer?.cancel();
    _expandTimer = null;
    _accumulatedScrollDelta = 0.0;
    if (isBarCollapsed.value) {
      isBarCollapsed.value = false;
    }
  }

  /// Navigates back to the Home tab.
  void goToHome() => changeTab(0);

  @override
  void onClose() {
    _expandTimer?.cancel();
    _expandTimer = null;
    super.onClose();
  }
}
