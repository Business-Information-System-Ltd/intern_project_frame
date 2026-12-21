import 'dart:convert';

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

  Future<UserDto> getProfile() async {
    final response = await client.get(
      Uri.parse('$baseUrl/users/me/'),
    );

    if (response.statusCode == 200) {
      return UserDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception('Failed to load profile (${response.statusCode})');
  }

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

    throw Exception('Failed to update profile (${response.statusCode})');
  }
}