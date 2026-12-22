import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../service/user_api_service.dart';

final userApiServiceProvider = Provider<UserApiService>((ref) {
  final client = http.Client();

  ref.onDispose(() {
    client.close();
  });

  return UserApiService(
    client: client,
    baseUrl: 'http://127.0.0.1:8000/inventory',
  );
});