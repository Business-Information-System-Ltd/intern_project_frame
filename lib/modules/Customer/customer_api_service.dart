import 'package:dio/dio.dart';

class CustomerApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/inventory';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  Future<Map<String, dynamic>> getDashboardData(String token) async {
    try {
      final response = await _dio.get(
        '/users/me/',
        options: Options(
          headers: {
            'Authorization': 'Token $token',
          },
        ),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data ?? e.message ?? 'Unable to load customer data',
      );
    }
  }
}