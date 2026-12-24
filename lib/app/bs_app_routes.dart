/*
===============================================================================
BizSoft Frontend Framework
File Name : bs_app_routes.dart
Purpose   : GoRouter setup with Customer and Merchant dashboard routing.
===============================================================================
*/

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// User module
import 'package:bizsoft_frontend_framework/modules/User/presentation/page/login_page.dart';
import 'package:bizsoft_frontend_framework/modules/User/presentation/page/user_profile_page.dart';
import 'package:bizsoft_frontend_framework/modules/User/data/mapper/user_provider.dart';

// Customer module
import 'package:bizsoft_frontend_framework/modules/Customer/customer_dashboard_page.dart';

// Merchant module
import 'package:bizsoft_frontend_framework/modules/Merchant/presentation/page/merchant_profile_page.dart';
import 'package:bizsoft_frontend_framework/modules/Merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/Merchant/data/repository/merchant_repository.dart';
import 'package:bizsoft_frontend_framework/modules/Merchant/presentation/page/merchant_registration_page.dart';
import 'package:bizsoft_frontend_framework/modules/Merchant/presentation/page/merchant_login_page.dart';

// Product module
import 'package:bizsoft_frontend_framework/modules/products/presentation/page/product_list_page.dart';

// Settings
import '../modules/settings/settings_system_page.dart';

// Sample pages
import '../sample/sample_home_page.dart';
import '../sample/material_widgets_gallery_page.dart';
import '../sample/sample_lookup_page.dart';
import '../sample/sample_master_form_page.dart';
import '../sample/sample_master_list_page.dart';
import '../sample/sample_report_page.dart';

// Application shell
import '../shared/layout/bs_app_shell.dart';
import '../shared/header/bs_user_menu.dart';

import 'bs_route_names.dart';

class BsAppRoutes {
  const BsAppRoutes._();

  static GoRouter createRouter() {
    final merchantApiService = MerchantApiService(
      baseUrl: 'http://127.0.0.1:8000/inventory',
    );

    final merchantRepository = MerchantRepository(
      apiService: merchantApiService,
    );

    return GoRouter(
      initialLocation: '/login',

      redirect: (context, state) {
        return null;
      },

      routes: [
        // =====================================================
        // CUSTOMER LOGIN
        // =====================================================

        GoRoute(
          name: 'login',
          path: '/login',
          builder: (context, state) {
            return Consumer(
              builder: (context, ref, child) {
                final userApi = ref.read(userApiServiceProvider);

                return UserLoginPage(
                  onLogin: (email, password) async {
                    // Customer login API
                    await userApi.login(email, password);

                    final prefs =
                        await SharedPreferences.getInstance();

                    // Remove old merchant session
                    await prefs.remove('merchant_data');
                    await prefs.remove('merchant_auth_token');

                    // Refresh header
                    ref.invalidate(bsLoggedInUserProvider);

                    // Navigate to Customer Dashboard
                    if (context.mounted) {
                      context.goNamed(BsRouteNames.home);
                    }
                  },
                  onRegister: (details) async {
                    await userApi.register(details.toJson());
                  },
                );
              },
            );
          },
        ),

        // =====================================================
        // MERCHANT REGISTRATION
        // =====================================================

        GoRoute(
          name: 'merchantRegistration',
          path: '/merchant/register',
          builder: (context, state) {
            return MerchantRegistrationPage(
              repository: merchantRepository,
              onRegistrationSuccess: (merchant) {
                context.goNamed('merchantLogin');
              },
            );
          },
        ),

        // =====================================================
        // MERCHANT LOGIN
        // =====================================================

        GoRoute(
          name: 'merchantLogin',
          path: '/merchant/login',
          builder: (context, state) {
            return Consumer(
              builder: (context, ref, child) {
                return MerchantLoginPage(
                  repository: merchantRepository,
                  onLoginSuccess: (merchant) async {
                    final prefs =
                        await SharedPreferences.getInstance();

                    // Remove old customer session
                    await prefs.remove('customer_data');
                    await prefs.remove('customer_auth_token');

                    // Save merchant information
                    final merchantData = {
                      'user_id': merchant.userId,
                      'username': merchant.username,
                      'email': merchant.email,
                      'full_name': merchant.fullName,
                      'phone': merchant.phone,
                      'address': merchant.address,
                      'role': merchant.role,
                      'shop_id': merchant.shopId,
                      'shop_name': merchant.shopName,
                      'shop_description': merchant.shopDescription,
                      'shop_phone': merchant.shopPhone,
                      'shop_address': merchant.shopAddress,
                      'wallet_phone': merchant.walletPhone,
                      'shop_status': merchant.shopStatus,
                    };

                    await prefs.setString(
                      'merchant_data',
                      jsonEncode(merchantData),
                    );

                    // Save merchant token
                    if (merchant.token != null &&
                        merchant.token!.isNotEmpty) {
                      await prefs.setString(
                        'merchant_auth_token',
                        merchant.token!,
                      );
                    } else {
                      debugPrint(
                        'ERROR: Merchant token is null or empty',
                      );
                    }

                    // Refresh header
                    ref.invalidate(bsLoggedInUserProvider);

                    if (!context.mounted) return;

                    // Merchant Default Home
                    context.go('/merchant/home');
                  },
                );
              },
            );
          },
        ),

        // =====================================================
        // MERCHANT PROFILE
        // =====================================================

        GoRoute(
          name: 'merchantProfile',
          path: '/merchant/profile',
          builder: (context, state) {
            return MerchantProfilePage(
              repository: merchantRepository,
            );
          },
        ),

        // =====================================================
        // APPLICATION SHELL
        // =====================================================

        ShellRoute(
          builder: (context, state, child) {
            return BsAppShell(child: child);
          },
          routes: [
            // CUSTOMER DASHBOARD / HOME
            GoRoute(
              name: BsRouteNames.home,
              path: '/',
              builder: (context, state) {
                return const CustomerDashboardPage();
              },
            ),

            // MERCHANT DEFAULT HOME
            GoRoute(
              path: '/merchant/home',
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

            // PRODUCT LIST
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

      errorBuilder: (context, state) {
        return Scaffold(
          body: Center(
            child: Text(
              state.error?.toString() ?? 'Page not found',
            ),
          ),
        );
      },
    );
  }
}