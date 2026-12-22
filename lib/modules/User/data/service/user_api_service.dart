
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../dto/user_dto.dart';
import '../dto/user_update_request.dart';

class UserApiService {
  final http.Client client;
  final String baseUrl;

  UserApiService({
    required this.client,
    required this.baseUrl,
  });

  // User login
  // No Authorization header is required for login.
  Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/login/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    debugPrint('Login status: ${response.statusCode}');
    debugPrint('Login response: ${response.body}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Login failed (${response.statusCode}): ${response.body}',
    );
  }

  // Customer signup
  Future<UserDto> register(Map<String, dynamic> data) async {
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

  // Get customer profile
  Future<UserDto> getProfile() async {
    final response = await client.get(
      Uri.parse('$baseUrl/users/me/'),
    );

    if (response.statusCode == 200) {
      return UserDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Failed to load profile (${response.statusCode})',
    );
  }

  // Update customer profile
  Future<UserDto> updateProfile(
    UserUpdateRequest request,
  ) async {
    final response = await client.patch(
      Uri.parse('$baseUrl/users/update-me/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      return UserDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception(
      'Failed to update profile (${response.statusCode})',
    );
  }
}
