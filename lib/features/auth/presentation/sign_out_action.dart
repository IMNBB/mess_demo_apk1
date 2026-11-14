import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/features/auth/data/auth_flow.dart';
import 'package:mess_demo_apk1/features/auth/data/user_data_reset.dart';

bool _signingOut = false;

/// Ends this device's session and returns to the welcome screen straight away: the local
/// session (secure storage, stored profile) is cleared at once and the server logout runs
/// in the background, so it works without a network and never makes the user wait.
/// A second tap while signing out is ignored.
Future<void> signOutAndExit(BuildContext context) async {
  if (_signingOut) {
    return;
  }
  _signingOut = true;
  try {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final localizations = AppLocalizations(
      container.read(selectedLanguageProvider),
    );

    await AuthFlow.signOut();
    navigator.pushNamedAndRemoveUntil(RouteConstants.welcome, (route) => false);
    messenger.showSnackBar(
      SnackBar(content: Text(localizations.text('auth.signedOut'))),
    );
    // The old screens are gone: now forget what was cached for this account.
    resetUserData(container);
  } finally {
    _signingOut = false;
  }
}
