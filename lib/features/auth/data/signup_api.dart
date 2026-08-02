import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/auth/data/signup_form_request.dart';
import 'package:mess_demo_apk1/features/auth/data/signup_form_response.dart';

class SignUpApiService {
  const SignUpApiService();

  Future<SignUpResponse> signUp(SignUpRequest request) async {
    final response = await http.post(
      ApiConfig.uri('/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return SignUpResponse.fromJson(decoded);
    }

    if (response.statusCode == 400) {
      throw Exception(_errorMessage(response, 'Could not create account.'));
    }

    throw Exception('Could not create account. Please try again.');
  }

  String _errorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      final detail = decoded is Map<String, dynamic> ? decoded['detail'] : null;
      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }
    } catch (_) {
      // Keep fallback if backend response is not JSON.
    }
    return fallback;
  }
}
