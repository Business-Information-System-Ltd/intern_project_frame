import 'package:bizsoft_frontend_framework/modules/Authentication/login_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material Market',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145DA0),
        ),
        useMaterial3: true,
      ),
      home: UserLoginPage(
        onLogin: (username, password) async {
          // Connect your existing login controller here.
        },
        onSignUp: () {
          // Navigate to your signup page here.
        },
      ),
    );
  }
}