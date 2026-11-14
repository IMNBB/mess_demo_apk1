import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';

class MonthlyRequestOwnerApiService {
  const MonthlyRequestOwnerApiService();

  Future<List<MonthlyRequestOwnerResponse>> getMonthlyRequests(
    int messId,
  ) async {
    final token = AuthSession.instance.accessToken;

    if (token == null) {
      throw Exception("Please login again");
    }

    final response = await http.get(
      ApiConfig.uri('/accept/monthly_request/mess/$messId/monthly_requests'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (e) =>
                MonthlyRequestOwnerResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception("Your session has expired. Please login again.");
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
    } catch (_) {}

    return 'Could not get monthly requests. Please try again later.';
  }
}
