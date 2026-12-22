
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../dto/user_dto.dart';
import '../dto/user_update_request.dart';

class UserApiService {
  final http.Client client;
  final String baseUrl;

  // Django REST Framework TokenAuthentication အတွက် Token ဖြစ်သည်။
  // JWT အသုံးပြုထားပါက 'Bearer' သို့ ပြောင်းပါ။
  final String authorizationScheme;

  UserApiService({
    required this.client,
    required this.baseUrl,
    this.authorizationScheme = 'Token',
  });

  // ============================================================
  // LOGIN
  // ============================================================

  Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/users/login/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    debugPrint('Login status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception(
        'Login failed (${response.statusCode}): ${response.body}',
      );
    }

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    // Get token from API response.
    final token = (
      responseData['token'] ??
      responseData['key'] ??
      responseData['access']
    )?.toString();

    if (token == null || token.trim().isEmpty) {
      throw Exception(
        'Login response does not contain a valid token.',
      );
    }

    // Get logged-in user information.
    final userData = responseData['user'] ?? responseData['data'];

    if (userData is! Map) {
      throw Exception(
        'Login response does not contain valid user information.',
      );
    }

    final user = Map<String, dynamic>.from(userData);

    // Save login information.
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'customer_auth_token',
      token,
    );

    await prefs.setString(
      'customer_data',
      jsonEncode(user),
    );

    debugPrint('Login successful.');
    debugPrint('User data saved successfully.');

    return responseData;
  }

  // ============================================================
  // AUTHORIZATION HEADERS
  // ============================================================

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('customer_auth_token');

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found. Please login again.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': '$authorizationScheme $token',
    };
  }

  // ============================================================
  // CUSTOMER SIGNUP
  // ============================================================

  Future<UserDto> register(
    Map<String, dynamic> data,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/users/register/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    debugPrint('Signup status: ${response.statusCode}');

    if (response.statusCode == 201) {
      return UserDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Registration failed (${response.statusCode}): ${response.body}',
    );
  }

  // ============================================================
  // GET CUSTOMER PROFILE
  // ============================================================

  Future<UserDto> getProfile() async {
    final headers = await _getAuthHeaders();

    final response = await client.get(
      Uri.parse('$baseUrl/users/me/'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      return UserDto.fromJson(data);
    }

    if (response.statusCode == 401 ||
        response.statusCode == 403) {
      throw Exception(
        'Session expired or permission denied. Please login again.',
      );
    }

    throw Exception(
      'Failed to load profile (${response.statusCode}): ${response.body}',
    );
  }

  // ============================================================
  // UPDATE CUSTOMER PROFILE
  // ============================================================

  Future<UserDto> updateProfile(
    UserUpdateRequest request,
  ) async {
    final headers = await _getAuthHeaders();

    final response = await client.patch(
      Uri.parse('$baseUrl/users/update-me/'),
      headers: headers,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      return UserDto.fromJson(data);
    }

    if (response.statusCode == 401 ||
        response.statusCode == 403) {
      throw Exception(
        'Session expired or permission denied. Please login again.',
      );
    }

    throw Exception(
      'Failed to update profile (${response.statusCode}): ${response.body}',
    );
  }

  // ============================================================
  // SIGN OUT
  // ============================================================

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('customer_auth_token');
    await prefs.remove('customer_data');

    debugPrint('User logged out successfully.');
  }
}
