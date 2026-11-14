import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';
import 'package:mess_demo_apk1/features/auth/data/signup_form_request.dart';

class SignUpApiService {
  const SignUpApiService();

  /// The backend answers 201 with the same body as login (tokens, user, startup flags).
  Future<LoginResponse> signUp(SignUpRequest request) async {
    final response = await ApiClient.instance.post(
      '/auth/register',
      body: request.toJson(),
      authenticated: false,
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return LoginResponse.fromJson(decoded as Map<String, dynamic>);
    }

    // 409 email already registered, 422 field errors (password rules, names, email).
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not create account. Please try again.',
    );
  }
}
