import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';

class FlexibleRequestOwnerApiService {
  const FlexibleRequestOwnerApiService();

  /// `GET /accept/flexible_request/flexible_requests?status=&limit=&offset=` (no mess id: the mess comes from the token).
  /// A plain array, newest first. [status] null = no filter.
  Future<List<FlexibleRequestOwnerResponse>> getFlexibleRequests({
    String? status,
    int limit = 20,
    int offset = 0,
  }) async {
    final query = <String, String>{
      if (status != null) 'status': status,
      'limit': '$limit',
      'offset': '$offset',
    };
    final response = await ApiClient.instance.get(
      '/accept/flexible_request/flexible_requests?${Uri(queryParameters: query).query}',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));

      return data
          .map((e) => FlexibleRequestOwnerResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not get requests. Please try again later.',
    );
  }

  /// `PATCH /accept_flexible_members/joining_request_flexible/approve`. Approve sends `{request_id, status: approved}` with NO reason key;
  /// reject sends `{request_id, status: rejected, rejection_reason}`.
  /// 404 not found, 409 already processed, 410 expired, 422 for a bad reason.
  Future<void> decideRequest(
    String requestId, {
    required bool approve,
    String? rejectionReason,
  }) async {
    final response = await ApiClient.instance.patch(
      '/accept_flexible_members/joining_request_flexible/approve',
      body: {
        'request_id': requestId,
        'status': approve ? 'approved' : 'rejected',
        if (!approve && rejectionReason != null)
          'rejection_reason': rejectionReason,
      },
    );

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not update the request. Please try again later.',
    );
  }
}
