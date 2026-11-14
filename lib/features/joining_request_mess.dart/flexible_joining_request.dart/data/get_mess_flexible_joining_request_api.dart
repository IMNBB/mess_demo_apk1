import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';

class FlexibleRequestOwnerApiService {
  const FlexibleRequestOwnerApiService();

  Future<List<FlexibleRequestOwnerResponse>> getFlexibleRequests(
    int messId,
  ) async {
    final response = await ApiClient.instance.get(
      '/accept/flexible_request/mess/$messId/flexible_requests',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map(
            (e) => FlexibleRequestOwnerResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not get flexible requests. Please try again later.',
    );
  }
}
