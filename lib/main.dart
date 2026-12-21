import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:bizsoft_frontend_framework/modules/Authentication/login_page.dart';
import 'package:bizsoft_frontend_framework/modules/user/data/service/user_api_service.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventory System',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145DA0),
        ),
      ),
      home: UserLoginPage(
        onLogin: (username, password) async {
          throw UnimplementedError('Login is not connected yet.');
        },
        onRegister: (details) async {
          await userApiService.register(details.toJson());
        },
      ),
    );
  }
}