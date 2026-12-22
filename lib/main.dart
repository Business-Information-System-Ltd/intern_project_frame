
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/modules/User/presentation/page/login_page.dart';
import 'package:bizsoft_frontend_framework/modules/User/data/service/user_api_service.dart';
import 'package:bizsoft_frontend_framework/app/bs_route_names.dart';
import 'package:bizsoft_frontend_framework/sample/sample_home_page.dart';

final userApiService = UserApiService(
  client: http.Client(),
  baseUrl: 'http://127.0.0.1:8000/inventory',
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => UserLoginPage(
            onLogin: (username, password) async {
              final result = await userApiService.login(
                username,
                password,
              );

              debugPrint('LOGIN SUCCESS');
              debugPrint('TOKEN: ${result['token']}');
              debugPrint('USER: ${result['user']}');
            },
            onRegister: (details) async {
              await userApiService.register(details.toJson());
            },
          ),
        ),
        GoRoute(
          path: '/',
          name: BsRouteNames.home,
          builder: (context, state) => const SampleHomePage(),
        ),
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Inventory System',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145DA0),
        ),
      ),
      routerConfig: router,
    );
  }
}
