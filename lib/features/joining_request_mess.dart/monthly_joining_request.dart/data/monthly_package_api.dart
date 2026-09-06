import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/features/customer_search/data/foodResponseOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

class MonthlyPackageRequestApiService {
  const MonthlyPackageRequestApiService();

  Future<PackageRequestResponse> createRequest(
    int messId,
    MonthlyPackageRequest request,
  ) async {
    final token = AuthSession.instance.accessToken;
    if (token == null) throw Exception("Please login again");
    print("monthly request body: ${request.toJson()}");
    final response = await http.post(
      ApiConfig.uri('/monthly_package_request/mess/$messId/monthly_request'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(request.toJson()),
    );

    print(" monthly request response: ${response.body}");

    if (response.statusCode == 200) {
      return PackageRequestResponse.fromJson(jsonDecode(response.body));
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
      if (detail is String && detail.trim().isNotEmpty) return detail;
    } catch (_) {}
    return 'Could not submit your request. Please try again later.';
  }
}
