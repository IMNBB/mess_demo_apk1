import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/network/api_client.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';
import 'package:mess_demo_apk1/features/auth/data/post_auth_router.dart';
import 'package:mess_demo_apk1/features/auth/data/user_data_reset.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

/// What happens after the server accepted a sign-up or a sign-in, and on sign-out.
class AuthFlow {
  const AuthFlow._();

  /// Stores the tokens (secure storage) and the non-secret profile values, and returns
  /// the screen to open. Returns null for admin accounts: the mobile app has no admin
  /// screens, so such a session is closed again and nothing is stored.
  static Future<PostAuthDestination?> completeSignIn(
    LoginResponse response,
  ) async {
    if (response.user.role == 'admin' || response.user.accountType == 'admin') {
      await _logoutOnServer(response.refreshToken);
      return null;
    }

    // A new login: refreshes started for an earlier login can no longer touch it.
    await AuthSession.instance.startSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await _saveProfile(response.user);
    return PostAuthRouter.fromStartupFlags(
      response.user,
      response.startupFlags,
    );
  }

  /// Signs out at once: the local session is cleared right away and the server logout runs
  /// in the background (it never blocks the screen, and failures are ignored). Pass the
  /// [container] to also forget the data cached for this account.
  static Future<void> signOut({ProviderContainer? container}) async {
    // A refresh may be running and rotating the refresh token: wait for it briefly so the
    // newest token is the one that gets revoked. A refresh that finishes later revokes its
    // own new token (see ApiClient).
    await ApiClient.instance.waitForRefresh();
    final refreshToken = AuthSession.instance.refreshToken;
    await clearLocalSession(container: container);
    if (refreshToken != null) {
      unawaited(_logoutOnServer(refreshToken));
    }
  }

  /// Removes tokens and the stored profile; keeps only the chosen language. Pass the
  /// [container] to also reset the cached data of the account (mess, members, search).
  static Future<void> clearLocalSession({ProviderContainer? container}) async {
    await AuthSession.instance.clear();
    final prefs = AppPreferences.instance;
    final language = prefs.readString(key: AppPreferences.keySelectedLanguage);
    await prefs.clear();
    if (language != null) {
      await prefs.saveString(
        key: AppPreferences.keySelectedLanguage,
        value: language,
      );
    }
    if (container != null) {
      resetUserData(container);
    }
  }

  static Future<void> _logoutOnServer(String refreshToken) async {
    try {
      await ApiClient.instance.post(
        '/auth/logout',
        body: {'refresh_token': refreshToken},
        authenticated: false,
      );
    } catch (_) {
      // Logging out locally must always work, even without a network.
    }
  }

  static Future<void> _saveProfile(LoginUser user) async {
    final prefs = AppPreferences.instance;
    await prefs.saveInt(key: AppPreferences.keyUserId, value: user.userId);
    await prefs.saveString(key: AppPreferences.keyEmail, value: user.email);
    await prefs.saveString(
      key: AppPreferences.keyFirstName,
      value: user.firstName,
    );
    await prefs.saveString(
      key: AppPreferences.keyLastName,
      value: user.lastName,
    );
    await prefs.saveString(key: AppPreferences.keyUserRole, value: user.role);
    await prefs.saveBool(key: AppPreferences.keyIsLoggedIn, value: true);
  }
}
