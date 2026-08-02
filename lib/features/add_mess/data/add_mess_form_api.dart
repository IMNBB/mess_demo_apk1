import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';

class AddMessFormApiService {
  const AddMessFormApiService();

  Future<void> submit(AddMessFormRequest request) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.post(
      ApiConfig.uri('/mess/add_mess'),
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
    return 'Could not submit your mess. Please try again.';
  }

  Future<void> saveBasic(AddMessBasicDraftRequest request) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.patch(
      ApiConfig.uri('/mess/draft/basic'),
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

  Future<void> saveServiceOptions(
    AddMessServiceOptionsDraftRequest request,
  ) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.patch(
      ApiConfig.uri('/mess/draft/services'),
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

  Future<void> saveTimings(AddMessTimingsDraftRequest request) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.patch(
      ApiConfig.uri('/mess/draft/timings'),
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

  Future<void> savePackages(AddMessPackagesDraftRequest request) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.patch(
      ApiConfig.uri('/mess/draft/packages'),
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

  Future<void> submitDraftForReview() async {
    final token = AuthSession.instance.accessToken;
    if (token == null) {
      throw Exception('Please sign in again.');
    }

    final response = await http.post(
      ApiConfig.uri('/mess/draft/submit'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Your session expired. Please sign in again.');
    }

    throw Exception(_errorMessage(response));
  }
}
