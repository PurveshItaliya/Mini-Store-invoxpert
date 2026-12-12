// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/deep_link/deep_link_service.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/services/auth_service.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  Get.put<ThemeController>(ThemeController(), permanent: true);
  Get.put<StoreService>(StoreService(), permanent: true);
  await Get.putAsync<ApiService>(
    () => ApiService().init(enableLogging: kDebugMode),
    permanent: true,
  );
  await Get.putAsync<AuthService>(
    () => AuthService().init(),
    permanent: true,
  );
  await Get.putAsync<DeepLinkService>(
    () => DeepLinkService().init(),
    permanent: true,
  );

  runApp(const MiniStoreApp());
}