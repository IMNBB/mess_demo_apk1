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
    this.errorMessages = const <String>[],
    this.retryAfterSeconds,
  });

  final String message;
  final int? statusCode;

  /// First server message per field (`email`, `password`, `first_name`, `last_name`...).
  final Map<String, String> fieldErrors;

  /// Every message of a 422 `errors` list, in order (empty for other errors).
  final List<String> errorMessages;

  /// For a 429 (too many requests): how many seconds to wait, from the `Retry-After`
  /// header, else from the number in the server message. Null when unknown or for any
  /// other status.
  final int? retryAfterSeconds;

  /// True for HTTP 429: a rate limit was hit. It never means the session ended.
  bool get isTooManyRequests => statusCode == 429;

  factory ApiException.fromResponse(
    http.Response response, {
    required String fallback,
  }) {
    String message = fallback;
    final fieldErrors = <String, String>{};
    final errorMessages = <String>[];

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is List) {
          for (final item in errors) {
            if (item is Map<String, dynamic>) {
              final field = item['field'];
              final text = item['message'];
              if (text is String && text.trim().isNotEmpty) {
                errorMessages.add(text.trim());
              }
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
      errorMessages: response.statusCode == 422 ? errorMessages : const [],
      retryAfterSeconds: response.statusCode == 429
          ? _retryAfter(response, message)
          : null,
    );
  }

  /// Seconds to wait after a 429: the `Retry-After` header (whole seconds), else the
  /// number in the server message ('... try again in N seconds.'). Null when neither
  /// gives a positive number.
  static int? _retryAfter(http.Response response, String message) {
    // The http package gives header names in lower case.
    final header = int.tryParse(response.headers['retry-after']?.trim() ?? '');
    if (header != null && header > 0) {
      return header;
    }
    final match = RegExp(
      r'(\d+)\s*second',
      caseSensitive: false,
    ).firstMatch(message);
    final fromMessage = match == null ? null : int.tryParse(match.group(1)!);
    if (fromMessage != null && fromMessage > 0) {
      return fromMessage;
    }
    return null;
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
