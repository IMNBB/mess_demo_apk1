import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_request.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';

class AuthApiService {
  const AuthApiService();

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await http.post(
      ApiConfig.uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return LoginResponse.fromJson(decoded);
    }

    if (response.statusCode == 401) {
      throw Exception('Invalid email or password.');
    }

    throw Exception('Could not sign in. Please try again.');
  }
}
