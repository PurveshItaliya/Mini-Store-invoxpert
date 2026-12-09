import 'package:get/get.dart';
import 'package:mini_store_application/core/navigation/app_page_transition.dart';
import 'app_routes.dart';

/// Maps route names to screen widgets and their bindings.
class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes =
      <GetPage>[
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
