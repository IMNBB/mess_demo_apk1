import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/features/owner_status/data/owner_mess_out.dart';

class MessDetails {
  // Constructor
  const MessDetails();

  /// `GET /messes/me`: the signed-in owner's own mess (403 for customer/admin accounts,
  /// 404 for an owner who has no mess yet).
  Future<OwnerMessOut> getMessDetails() async {
    final response = await ApiClient.instance.get('/messes/me');

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return OwnerMessOut.fromJson(decoded);
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not load your mess details. Please try again later.',
    );
  }
}
