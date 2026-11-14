import 'dart:async';

import 'package:mess_demo_apk1/core/auth/token_store.dart';

/// Holds the signed-in session (access + refresh token) in memory and mirrors it into
/// secure storage so it survives app restarts. The refresh token rotates: after every
/// refresh BOTH tokens must be replaced (`setTokens`).
class AuthSession {
  AuthSession._();

  static final AuthSession instance = AuthSession._();

  /// Text used when the session ends without a more specific server message.
  static const String defaultExpiredMessage =
      'Your session expired. Please sign in again.';

  final TokenStore _store = TokenStore();
  final StreamController<String> _expired =
      StreamController<String>.broadcast();

  String? accessToken;
  String? refreshToken;

  /// Fires (with a user-facing message) when the session ended on its own: refresh
  /// failed, or the account was locked. The UI listens and returns to sign-in.
  Stream<String> get onSessionExpired => _expired.stream;

  /// True when there is something to sign in with (an access or a refresh token).
  bool get hasSession => accessToken != null || refreshToken != null;

  bool get isLoggedIn => accessToken != null;

  /// Call once at startup, before the first screen.
  Future<void> load() async {
    final (access, refresh) = await _store.read();
    accessToken = access;
    refreshToken = refresh;
  }

  int _generation = 0;

  /// Identifies the current login. It changes whenever a session starts (sign-in, sign-up)
  /// or ends (sign-out, expiry), but NOT when the tokens of the same login are replaced by
  /// a refresh. Refreshes and retries that were started for an earlier login compare it so
  /// they can never revive, overwrite or act inside a different session.
  int get generation => _generation;

  /// Starts a NEW session after a successful sign-in or sign-up.
  Future<void> startSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    _generation++;
    await _writeTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  /// Replaces BOTH tokens of the CURRENT session after a refresh (the refresh token rotates).
  Future<void> setTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _writeTokens(accessToken: accessToken, refreshToken: refreshToken);
  }

  Future<void> _writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    await _store.save(accessToken: accessToken, refreshToken: refreshToken);
  }

  /// Signs out locally (tokens removed from memory and secure storage).
  Future<void> clear() async {
    _generation++;
    accessToken = null;
    refreshToken = null;
    await _store.clear();
  }

  /// Ends the session because the server no longer accepts it, and tells the UI.
  Future<void> expire({String? message}) async {
    final hadSession = hasSession;
    await clear();
    if (hadSession) {
      _expired.add(message ?? defaultExpiredMessage);
    }
  }
}
