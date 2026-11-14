import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error raised by the API layer. `toString()` returns only the user-facing message so
/// existing screens that show `error.toString()` keep working.
///
/// The backend error body is `{status, error, message}` (plus `errors[{field, message}]`
/// on 422). Only `message` and the field messages are used; nothing else from the body
/// is kept or logged.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const <String, String>{},
  });

  final String message;
  final int? statusCode;

  /// First server message per field (`email`, `password`, `first_name`, `last_name`...).
  final Map<String, String> fieldErrors;

  factory ApiException.fromResponse(
    http.Response response, {
    required String fallback,
  }) {
    String message = fallback;
    final fieldErrors = <String, String>{};

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is List) {
          for (final item in errors) {
            if (item is Map<String, dynamic>) {
              final field = item['field'];
              final text = item['message'];
              if (field is String && text is String && text.trim().isNotEmpty) {
                fieldErrors.putIfAbsent(field, () => text.trim());
              }
            }
          }
        }

        final serverMessage = decoded['message'];
        if (response.statusCode == 422 && fieldErrors.isNotEmpty) {
          message = fieldErrors.values.first;
        } else if (serverMessage is String && serverMessage.trim().isNotEmpty) {
          message = serverMessage.trim();
        }
      }
    } catch (_) {
      // Not JSON: keep the fallback text.
    }

    return ApiException(
      message,
      statusCode: response.statusCode,
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() => message;
}

/// The server could not be reached (no network, timeout, refused connection).
class NetworkException extends ApiException {
  const NetworkException()
    : super('Cannot reach the server. Check your connection and try again.');
}

/// The session is over (refresh failed or the account is locked): go back to sign-in.
class SessionExpiredException extends ApiException {
  const SessionExpiredException([
    super.message = 'Your session expired. Please sign in again.',
  ]);
}
