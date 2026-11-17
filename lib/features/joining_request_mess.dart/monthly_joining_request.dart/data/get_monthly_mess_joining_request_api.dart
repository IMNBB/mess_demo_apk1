import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';

class MonthlyRequestOwnerApiService {
  const MonthlyRequestOwnerApiService();

  Future<List<MonthlyRequestOwnerResponse>> getMonthlyRequests(
    int messId,
  ) async {
    final response = await ApiClient.instance.get(
      '/accept/monthly_request/mess/$messId/monthly_requests',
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

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not get monthly requests. Please try again later.',
    );
  }

  /// `PATCH /accept_monthly_members/joining_request/approve` with `{request_id, status: approved|rejected}`.
  /// 404 not found, 409 already processed, 410 expired (the server message is surfaced).
  /// No reject reason is sent yet (planned for a later phase).
  Future<void> decideRequest(int requestId, {required bool approve}) async {
    final response = await ApiClient.instance.patch(
      '/accept_monthly_members/joining_request/approve',
      body: {
        'request_id': requestId,
        'status': approve ? 'approved' : 'rejected',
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
