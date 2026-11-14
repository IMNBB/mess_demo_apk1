import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_request.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';

class AuthApiService {
  const AuthApiService();

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await ApiClient.instance.post(
      '/auth/login',
      body: request.toJson(),
      authenticated: false,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return LoginResponse.fromJson(decoded as Map<String, dynamic>);
    }

    // 401 wrong email/password, 403 locked (the message says how long), 422 invalid input.
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not sign in. Please try again.',
    );
  }
}
