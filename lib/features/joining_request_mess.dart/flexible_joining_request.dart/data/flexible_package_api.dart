import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

class FlexiblePackageRequestApiService {
  const FlexiblePackageRequestApiService();

  Future<PackageRequestResponse> createRequest(
    int messId,
    FlexiblePackageRequest request,
  ) async {
    final response = await ApiClient.instance.post(
      '/flexible_package_request/mess/$messId/flexible_request',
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
