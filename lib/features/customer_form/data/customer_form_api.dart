import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_request.dart';

class CustomerFormApiService {
  const CustomerFormApiService();

  Future<void> submit(CustomerFormRequest request) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.post(
      ApiConfig.uri('/customer/customer_form'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Your session expired. Please sign in again.');
    }

    throw Exception(_errorMessage(response));
  }

  String _errorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      final detail = body is Map<String, dynamic> ? body['detail'] : null;
      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }
    } catch (_) {
      // If backend does not return JSON, show a stable user-facing message.
    }
    return 'Could not save your details. Please try again.';
  }
}
