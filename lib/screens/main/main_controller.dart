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
  }

  /// Navigates back to the Home tab.
  void goToHome() => changeTab(0);
}
