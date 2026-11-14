import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the login tokens in the platform's encrypted storage (Android Keystore).
/// Tokens are never written to shared_preferences, logs or screens.
///
/// Both tokens are stored together as ONE value under ONE key, so a crash can never leave
/// an access token from one login next to a refresh token from another.
class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _sessionKey = 'auth_session';

  // Entries written by an earlier build (two separate keys). They are only removed, never
  // read: such a device simply counts as "no session" and the user signs in again.
  static const String _legacyAccessKey = 'access_token';
  static const String _legacyRefreshKey = 'refresh_token';

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    final value = jsonEncode(<String, String>{
      'access': accessToken,
      'refresh': refreshToken,
    });
    await _storage.write(key: _sessionKey, value: value);
  }

  /// Returns `(accessToken, refreshToken)`; any storage or format problem counts as "no session".
  Future<(String?, String?)> read() async {
    try {
      final raw = await _storage.read(key: _sessionKey);
      if (raw == null) {
        return (null, null);
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final access = decoded['access'];
        final refresh = decoded['refresh'];
        if (access is String && refresh is String) {
          return (access, refresh);
        }
      }
      return (null, null);
    } catch (_) {
      return (null, null);
    }
  }

  Future<void> clear() async {
    await _deleteQuietly(_sessionKey);
    await _deleteQuietly(_legacyAccessKey);
    await _deleteQuietly(_legacyRefreshKey);
  }

  Future<void> _deleteQuietly(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Nothing else to do: the in-memory session is cleared by the caller.
    }
  }
}
