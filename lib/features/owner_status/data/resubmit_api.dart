import 'dart:convert';

import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// Answer of `POST /messes/me/resubmit`: `{message, mess_id, next_screen}`.
class ResubmitResult {
  const ResubmitResult({required this.message, required this.nextScreen});

  final String message;
  final String nextScreen;
}

class ResubmitMessApiService {
  const ResubmitMessApiService();

  /// Rejected -> pending. Idempotent on the server (a second call answers 200 again).
  Future<ResubmitResult> resubmit() async {
    final response = await ApiClient.instance.post('/messes/me/resubmit');

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return ResubmitResult(
            message: decoded['message'] as String? ?? '',
            nextScreen: decoded['next_screen'] as String? ?? 'mess_review',
          );
        }
      } catch (_) {
        // Unreadable body: falls through to the ApiException below.
      }
    }

    throw ApiException.fromResponse(
      response,
      fallback: 'Could not send your mess for review again. Please try again.',
    );
  }
}
