// /*
// ===============================================================================
//  BizSoft Frontend Framework
// ===============================================================================

//  File Name    : bs_app_routes.dart
//  Purpose      : go_router setup with BizSoft ERP shell integration.
//  Company      : BizSoft Systems
//  Created By   : BizSoft Frontend Framework Team

//  Notes        :
//  - This is a common framework widget or source file.
//  - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
//  - Use Theme.of(context) to support future theme changes where UI styling is needed.
//  - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

// ===============================================================================
// */
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import '../modules/settings/settings_profile_page.dart';
// import '../modules/settings/settings_system_page.dart';
// import '../sample/sample_home_page.dart';
// import '../sample/material_widgets_gallery_page.dart';
// import '../sample/sample_lookup_page.dart';
// import '../sample/sample_master_form_page.dart';
// import '../sample/sample_master_list_page.dart';
// import '../sample/sample_report_page.dart';
// import '../shared/layout/bs_app_shell.dart';
// import 'bs_route_names.dart';

// import '../modules/User/presentation/page/login_page.dart';
// import '../modules/User/data/mapper/user_provider.dart';

// import 'package:bizsoft_frontend_framework/modules/User/presentation/page/user_profile_page.dart';
// class BsAppRoutes {
//   const BsAppRoutes._();

//   static GoRouter createRouter() {
//     return GoRouter(
//       initialLocation: '/login',
//       redirect: (context, state) {
//         // Add authentication redirect here later.
//         return null;
//       },
//       routes: [
//         GoRoute(
//   name: 'login',
//   path: '/login',
//   builder: (context, state) {
//     return Consumer(
//       builder: (context, ref, child) {
//         final userApi = ref.read(userApiServiceProvider);

//         return UserLoginPage(
//           onLogin: (username, password) async {
//             await userApi.login(username, password);
//           },
//           onRegister: (details) async {
//             await userApi.register(details.toJson());
//           },
//         );
//       },
//     );
//   },
// ),
//         ShellRoute(
//           builder: (context, state, child) => BsAppShell(child: child),
//           routes: [
//             GoRoute(
//               name: BsRouteNames.home,
//               path: '/',
//               builder: (context, state) => const SampleHomePage(),
//             ),
//             GoRoute(
//               name: BsRouteNames.sampleMasterList,
//               path: '/sample/master-list',
//               builder: (context, state) => const SampleMasterListPage(),
//             ),
//             GoRoute(
//               name: BsRouteNames.sampleMasterForm,
//               path: '/sample/master-form',
//               builder: (context, state) => const SampleMasterFormPage(),
//             ),
//             GoRoute(
//               name: BsRouteNames.sampleLookup,
//               path: '/sample/lookup',
//               builder: (context, state) => const SampleLookupPage(),
//             ),
//             GoRoute(
//               name: BsRouteNames.sampleReport,
//               path: '/sample/report',
//               builder: (context, state) => const SampleReportPage(),
//             ),
//             GoRoute(
//               name: BsRouteNames.sampleMaterialWidgets,
//               path: '/sample/material-widgets',
//               builder: (context, state) => const MaterialWidgetsGalleryPage(),
//             ),

//             GoRoute(
//               name: BsRouteNames.settingsProfile,
//               path: '/settings/profile',
//               builder: (context, state) => const SettingsProfilePage(),
//             ),

//             GoRoute(
//               name: BsRouteNames.settingsSystem,
//               path: '/settings/system',
//               builder: (context, state) => const SettingsSystemPage(),
//             ),
//           ],
//         ),
//       ],
//       errorBuilder: (context, state) => Scaffold(
//         body: Center(child: Text(state.error?.toString() ?? 'Page not found')),
//       ),
//     );
//   }
// }

/*
===============================================================================
BizSoft Frontend Framework
File Name : bs_app_routes.dart
Purpose   : GoRouter setup with BizSoft ERP shell integration.
===============================================================================
*/

import 'package:bizsoft_frontend_framework/modules/products/presentation/page/product_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/modules/User/presentation/page/login_page.dart';
import 'package:bizsoft_frontend_framework/modules/User/presentation/page/user_profile_page.dart';

import '../modules/User/data/mapper/user_provider.dart';
import '../modules/settings/settings_system_page.dart';

import '../sample/sample_home_page.dart';
import '../sample/material_widgets_gallery_page.dart';
import '../sample/sample_lookup_page.dart';
import '../sample/sample_master_form_page.dart';
import '../sample/sample_master_list_page.dart';
import '../sample/sample_report_page.dart';

import '../shared/layout/bs_app_shell.dart';

import 'bs_route_names.dart';

class BsAppRoutes {
  const BsAppRoutes._();

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/login',

      redirect: (context, state) {
        // Authentication redirect can be added later.
        return null;
      },

      routes: [
        // LOGIN ROUTE
        GoRoute(
          name: 'login',
          path: '/login',
          builder: (context, state) {
            return Consumer(
              builder: (context, ref, child) {
                final userApi = ref.read(userApiServiceProvider);

                return UserLoginPage(
                  onLogin: (username, password) async {
                    await userApi.login(username, password);
                  },
                  onRegister: (details) async {
                    await userApi.register(details.toJson());
                  },
                );
              },
            );
          },
        ),

        // APPLICATION SHELL
        ShellRoute(
          builder: (context, state, child) {
            return BsAppShell(child: child);
          },

          routes: [
            // HOME
            GoRoute(
              name: BsRouteNames.home,
              path: '/',
              builder: (context, state) {
                return const SampleHomePage();
              },
            ),

            // SAMPLE MASTER LIST
            GoRoute(
              name: BsRouteNames.sampleMasterList,
              path: '/sample/master-list',
              builder: (context, state) {
                return const SampleMasterListPage();
              },
            ),

            // SAMPLE MASTER FORM
            GoRoute(
              name: BsRouteNames.sampleMasterForm,
              path: '/sample/master-form',
              builder: (context, state) {
                return const SampleMasterFormPage();
              },
            ),

            // SAMPLE LOOKUP
            GoRoute(
              name: BsRouteNames.sampleLookup,
              path: '/sample/lookup',
              builder: (context, state) {
                return const SampleLookupPage();
              },
            ),

            // SAMPLE REPORT
            GoRoute(
              name: BsRouteNames.sampleReport,
              path: '/sample/report',
              builder: (context, state) {
                return const SampleReportPage();
              },
            ),

            // MATERIAL WIDGETS
            GoRoute(
              name: BsRouteNames.sampleMaterialWidgets,
              path: '/sample/material-widgets',
              builder: (context, state) {
                return const MaterialWidgetsGalleryPage();
              },
            ),

            // USER PROFILE
            GoRoute(
              name: BsRouteNames.settingsProfile,
              path: '/settings/profile',
              builder: (context, state) {
                return const UserProfilePage();
              },
            ),

            // SYSTEM SETTINGS
            GoRoute(
              name: BsRouteNames.settingsSystem,
              path: '/settings/system',
              builder: (context, state) {
                return const SettingsSystemPage();
              },
            ),

            GoRoute(
              name: BsRouteNames.productList,
              path: '/products',
              builder: (context, state) {
                return const ProductListPage();
              },
            ),
          ],
        ),
      ],

      // ERROR PAGE
      errorBuilder: (context, state) {
        return Scaffold(
          body: Center(
            child: Text(state.error?.toString() ?? 'Page not found'),
          ),
        );
      },
    );
  }
}
