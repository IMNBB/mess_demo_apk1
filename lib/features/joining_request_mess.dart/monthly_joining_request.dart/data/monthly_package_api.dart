import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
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
    final response = await ApiClient.instance.post(
      '/monthly_package_request/mess/$messId/monthly_request',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return PackageRequestResponse.fromJson(jsonDecode(response.body));
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your request. Please try again later.',
    );
  }
}
