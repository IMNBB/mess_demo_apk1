import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

class FlexiblePackageRequestApiService {
  const FlexiblePackageRequestApiService();

  /// `POST /flexible_package_request/mess/{mess_id}/flexible_request` (one food type per call).
  Future<PackageRequestResponse> createRequest(
    String messId,
    FlexiblePackageRequest request,
  ) async {
    final response = await ApiClient.instance.post(
      '/flexible_package_request/mess/$messId/flexible_request',
      body: request.toJson(),
    );

    if (response.statusCode == 200) {
      return PackageRequestResponse.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not submit your request. Please try again later.',
    );
  }

  /// `PATCH /flexible_package_request/requests/{request_id}/cancel` (own pending request,
  /// before `cancel_until_at`). Not wired to a screen yet.
  Future<PackageRequestResponse> cancelRequest(String requestId) async {
    final response = await ApiClient.instance.patch(
      '/flexible_package_request/requests/$requestId/cancel',
    );

    if (response.statusCode == 200) {
      return PackageRequestResponse.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    }
    throw ApiException.fromResponse(
      response,
      fallback: 'Could not cancel your request. Please try again later.',
    );
  }
}
