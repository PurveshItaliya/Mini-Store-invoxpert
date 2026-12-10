import 'package:get/get.dart';
import 'package:mini_store_application/core/navigation/app_page_transition.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/main/main_controller.dart';
import 'package:mini_store_application/screens/main/main_screen.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';
import 'package:mini_store_application/screens/selectCompany/select_company.dart';
import 'package:mini_store_application/screens/selectCompany/select_company_controller.dart';
import 'package:mini_store_application/screens/splash/splash_controller.dart';
import 'package:mini_store_application/screens/splash/splash_screen.dart';
import 'package:mini_store_application/screens/view_card/view_card_controller.dart';

import 'app_routes.dart';

/// Maps route names to screen widgets and their bindings.
class AppPages {
  AppPages._();

  static const initial = AppRoutes.selectCompany;

  static final routes =
      <GetPage>[
        GetPage(
          name: AppRoutes.selectCompany,
          page: () => const SelectCompanyScreen(),
          binding: BindingsBuilder(() {
            Get.put(SelectCompanyController());
          }),
        ),
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashScreen(),
          binding: BindingsBuilder(() {
            Get.put(SplashController());
          }),
        ),
        GetPage(
          name: AppRoutes.main,
          page: () => const MainScreen(),
          binding: BindingsBuilder(() {
            Get.put(MainController());
            Get.put(HomeController());
            Get.lazyPut<ViewCardController>(() => ViewCardController());
            Get.lazyPut<MyProfileController>(() => MyProfileController());
          }),
        ),
      ].map((page) {
        if (page.name != AppRoutes.splash &&
            page.name != AppRoutes.main &&
            page.transition == null &&
            page.customTransition == null) {
          return GetPage(
            name: page.name,
            page: page.page,
            binding: page.binding,
            bindings: page.bindings,
            middlewares: page.middlewares,
            opaque: page.opaque,
            customTransition: SlideUpWithScaleBackTransition(),
            transitionDuration: const Duration(milliseconds: 300),
          );
        }
        return page;
      }).toList();
}
