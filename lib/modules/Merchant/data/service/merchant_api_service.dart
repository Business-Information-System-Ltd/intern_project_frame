
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../dto/merchant_dto.dart';

class MerchantApiService {
  final http.Client client;
  final String baseUrl;
  final String authorizationScheme;

  MerchantApiService({
    required this.baseUrl,
    http.Client? client,
    this.authorizationScheme = 'Token',
  }) : client = client ?? http.Client();

  // ============================================================
  // MERCHANT LOGIN
  // ============================================================

  Future<Map<String, dynamic>> login(
    MerchantLoginDto data,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/merchant/login/'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(data.toJson()),
    );

    debugPrint('Merchant login status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw Exception(
        'Merchant login failed (${response.statusCode}): ${response.body}',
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
        'Merchant login response does not contain a valid token.',
      );
    }

    // Get merchant information.
    final merchantData =
        responseData['merchant'] ?? responseData['user'] ?? responseData['data'];

    if (merchantData is! Map) {
      throw Exception(
        'Merchant login response does not contain valid merchant information.',
      );
    }

    final merchant = Map<String, dynamic>.from(merchantData);

    // Save merchant token and information.
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'merchant_auth_token',
      token,
    );

    await prefs.setString(
      'merchant_data',
      jsonEncode(merchant),
    );

    debugPrint('Merchant login successful.');
    debugPrint('Merchant token saved: ${token.isNotEmpty}');
    debugPrint('Merchant data saved successfully.');

    return responseData;
  }

  // ============================================================
  // AUTHORIZATION HEADERS
  // ============================================================

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('merchant_auth_token');

    if (token == null || token.trim().isEmpty) {
      throw Exception(
        'Merchant authentication token not found. Please login again.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': '$authorizationScheme $token',
    };
  }

  // ============================================================
  // MERCHANT REGISTER
  // ============================================================

  Future<Map<String, dynamic>> register(
    MerchantRegistrationDto data,
  ) async {
    final response = await client.post(
      Uri.parse('$baseUrl/merchant/register/'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(data.toJson()),
    );

    return _handleResponse(response);
  }

  // ============================================================
  // GET MERCHANT PROFILE
  // ============================================================

  Future<Map<String, dynamic>> getProfile() async {
    final headers = await _getAuthHeaders();

    final response = await client.get(
      Uri.parse('$baseUrl/merchant/profile/'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ============================================================
  // UPDATE MERCHANT PROFILE
  // ============================================================

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final headers = await _getAuthHeaders();

    final response = await client.patch(
      Uri.parse('$baseUrl/merchant/profile/'),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // ============================================================
  // RESPONSE HANDLER
  // ============================================================

  Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid server response (${response.statusCode}).',
      );
    }

    if (decoded is! Map) {
      throw Exception('Unexpected server response format.');
    }

    final data = Map<String, dynamic>.from(decoded);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401 ||
        response.statusCode == 403) {
      throw Exception(
        'Session expired or permission denied. Please login again.',
      );
    }

    throw Exception(
      data['detail']?.toString() ??
          data['message']?.toString() ??
          data.toString(),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('merchant_auth_token');
    await prefs.remove('merchant_data');

    debugPrint('Merchant logged out successfully.');
  }

  void dispose() {
    client.close();
  }
}
