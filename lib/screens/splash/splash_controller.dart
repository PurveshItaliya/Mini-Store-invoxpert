import 'dart:async';

import 'package:get/get.dart';
import '../../routes/app_routes.dart';

/// Splash controller managing initial app launch delay, session verification,
/// and automatic routing to [AppRoutes.main] or [AppRoutes.welcome].
class SplashController extends GetxController {
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer(const Duration(milliseconds: 2500), () {
      // Get.offAllNamed(AppRoutes.main);
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
