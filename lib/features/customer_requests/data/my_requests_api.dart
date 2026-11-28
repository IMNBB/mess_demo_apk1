import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_api.dart';

/// The customer's own request lists and the cancel call.
class MyRequestsApiService {
  const MyRequestsApiService();

  static const pageSize = 20;

  /// `GET /customers/monthly-requests` or `/customers/flexible-requests` (customer token).
  /// A plain array, newest first. [status] null = no filter.
  Future<List<MyRequest>> fetch(
    RequestKind kind, {
    String? status,
    int limit = pageSize,
    int offset = 0,
  }) async {
    final query = <String, String>{
      if (status != null) 'status': status,
      'limit': '$limit',
      'offset': '$offset',
    };
    final path = kind == RequestKind.monthly
        ? '/customers/monthly-requests'
        : '/customers/flexible-requests';
    final response = await ApiClient.instance.get(
      '$path?${Uri(queryParameters: query).query}',
    );

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          return decoded
              .map((e) => MyRequest.fromJson(kind, e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {
        // A bad row: falls through to the ApiException below.
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load your requests. Please try again.',
    );
  }

  /// Cancels an own pending request (404, 409 and 410 carry the server's message).
  Future<void> cancel(MyRequest request) async {
    if (request.kind == RequestKind.monthly) {
      await const MonthlyPackageRequestApiService().cancelRequest(
        request.requestId,
      );
    } else {
      await const FlexiblePackageRequestApiService().cancelRequest(
        request.requestId,
      );
    }
  }
}
