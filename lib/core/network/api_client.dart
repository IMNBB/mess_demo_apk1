import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_config.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// The one place that talks to the backend: JSON headers, a 15 second timeout, the
/// bearer token, and automatic session refresh.
///
/// On a 401 from an authenticated call the client refreshes ONCE (concurrent calls wait
/// for the same refresh), saves BOTH new tokens (the refresh token rotates and the old
/// one stops working), and retries the original call exactly once. The session only ends
/// when the server says so (refresh answered 401, 403 for a locked account, or 422);
/// network trouble or a server error (500, 502, 429...) keeps the tokens and surfaces as
/// an error. A 403 on a normal call is never treated as session expiry.
///
/// A refresh, and the retry that follows it, only act inside the login they were started
/// for (`AuthSession.generation`): if the user signed out or signed in again meanwhile,
/// the answer is discarded instead of reviving or overwriting a session.
///
/// It never logs URLs, headers, tokens or response bodies.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const Duration timeout = Duration(seconds: 15);

  final http.Client _http = http.Client();
  Future<bool>? _refreshInFlight;
  int _refreshGeneration = -1;

  Future<http.Response> get(String path, {bool authenticated = true}) {
    return _send('GET', path, authenticated: authenticated);
  }

  Future<http.Response> post(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<http.Response> patch(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send('PATCH', path, body: body, authenticated: authenticated);
  }

  Future<http.Response> put(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send('PUT', path, body: body, authenticated: authenticated);
  }

  Future<http.Response> delete(String path, {bool authenticated = true}) {
    return _send('DELETE', path, authenticated: authenticated);
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
    required bool authenticated,
  }) async {
    if (!authenticated) {
      return _raw(method, path, body: body);
    }

    final session = AuthSession.instance;
    // The login this call belongs to. If it changes while we wait (sign-out, a new
    // sign-in) the call must not continue under the new login.
    final generation = session.generation;
    var token = session.accessToken;

    if (token == null) {
      // No access token (for example after a restart): try to get one with the refresh
      // token; without a refresh token there is no session at all.
      if (session.refreshToken == null) {
        await session.expire();
        throw const SessionExpiredException();
      }
      if (!await _refreshSession() || session.generation != generation) {
        throw const SessionExpiredException();
      }
      token = session.accessToken;
      if (token == null) {
        throw const SessionExpiredException();
      }
    }

    var response = await _raw(method, path, body: body, token: token);
    if (response.statusCode != 401) {
      return response;
    }

    // 401: refresh once, unless another call already replaced the token meanwhile.
    if (session.generation == generation && session.accessToken == token) {
      if (!await _refreshSession()) {
        throw const SessionExpiredException();
      }
    }

    final newToken = session.accessToken;
    if (session.generation != generation || newToken == null) {
      // Signed out (or signed in as someone else) while refreshing: do not retry.
      throw const SessionExpiredException();
    }

    response = await _raw(method, path, body: body, token: newToken);
    if (response.statusCode == 401) {
      if (session.generation == generation) {
        await session.expire();
      }
      throw const SessionExpiredException();
    }
    return response;
  }

  /// Single-flight refresh: concurrent callers of the same login share one
  /// `/auth/refresh` request. A refresh that belongs to an older login is never joined.
  Future<bool> _refreshSession() {
    final session = AuthSession.instance;
    final running = _refreshInFlight;
    if (running != null && _refreshGeneration == session.generation) {
      return running;
    }
    _refreshGeneration = session.generation;
    final future = _doRefresh();
    _refreshInFlight = future;
    unawaited(
      future.then<void>(
        (_) => _forget(future),
        onError: (Object _) => _forget(future),
      ),
    );
    return future;
  }

  void _forget(Future<bool> future) {
    if (identical(_refreshInFlight, future)) {
      _refreshInFlight = null;
    }
  }

  /// Waits (at most [timeout]) for a refresh that is running right now, so sign-out reads
  /// the newest refresh token. Never throws.
  Future<void> waitForRefresh({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final running = _refreshInFlight;
    if (running == null) {
      return;
    }
    try {
      await running.timeout(timeout);
    } catch (_) {
      // Timed out or the refresh failed: sign-out goes on with what it has.
    }
  }

  /// true = tokens replaced; false = the session is over or was replaced (the session is
  /// cleared when it was ended here). Throws [NetworkException] when the server cannot be
  /// reached and [ApiException] for unexpected server answers: the session is kept then.
  Future<bool> _doRefresh() async {
    final session = AuthSession.instance;
    final generation = session.generation;
    final refresh = session.refreshToken;
    if (refresh == null) {
      await session.expire();
      return false;
    }

    final response = await _raw(
      'POST',
      '/auth/refresh',
      body: {'refresh_token': refresh},
    );

    // The user may have signed out, or signed in again, while the request was running.
    final sameLogin = session.generation == generation;

    if (response.statusCode == 200) {
      final pair = _readTokenPair(response);
      if (pair == null) {
        throw ApiException.fromResponse(
          response,
          fallback: 'Could not refresh your session. Please try again.',
        );
      }
      final (newAccess, newRefresh) = pair;
      if (!sameLogin) {
        // The login ended while refreshing. The new refresh token was issued for it, so
        // revoke it on the server (best effort) instead of storing it.
        unawaited(_revokeOnServer(newRefresh));
        return false;
      }
      // Both tokens must be replaced: the old refresh token no longer works.
      await session.setTokens(accessToken: newAccess, refreshToken: newRefresh);
      return true;
    }

    // 401 (expired / revoked / reused), 403 (locked account) and 422 (malformed token)
    // mean the server no longer accepts this session.
    if (response.statusCode == 401 ||
        response.statusCode == 403 ||
        response.statusCode == 422) {
      if (sameLogin) {
        final message = response.statusCode == 403
            ? ApiException.fromResponse(
                response,
                fallback: AuthSession.defaultExpiredMessage,
              ).message
            : null;
        await session.expire(message: message);
      }
      return false;
    }

    // Anything else (500, 502, 429, an HTML error page from a proxy...) says nothing about
    // the session itself: keep the tokens and report the problem.
    throw ApiException.fromResponse(
      response,
      fallback: 'The server had a problem. Please try again.',
    );
  }

  (String, String)? _readTokenPair(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final access = decoded['access_token'];
        final refresh = decoded['refresh_token'];
        if (access is String && refresh is String) {
          return (access, refresh);
        }
      }
    } catch (_) {
      // Unreadable answer: handled by the caller.
    }
    return null;
  }

  Future<void> _revokeOnServer(String refreshToken) async {
    try {
      await _raw('POST', '/auth/logout', body: {'refresh_token': refreshToken});
    } catch (_) {
      // Best effort only.
    }
  }

  Future<http.Response> _raw(
    String method,
    String path, {
    Object? body,
    String? token,
  }) async {
    final uri = ApiConfig.uri(path);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);

    try {
      final Future<http.Response> request = switch (method) {
        'GET' => _http.get(uri, headers: headers),
        'POST' => _http.post(uri, headers: headers, body: encoded),
        'PATCH' => _http.patch(uri, headers: headers, body: encoded),
        'PUT' => _http.put(uri, headers: headers, body: encoded),
        'DELETE' => _http.delete(uri, headers: headers),
        _ => throw ArgumentError('Unsupported HTTP method: $method'),
      };
      return await request.timeout(timeout);
    } on TimeoutException {
      throw const NetworkException();
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }
}
