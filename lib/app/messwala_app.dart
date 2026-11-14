import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/app/app_router.dart';
import 'package:mess_demo_apk1/app/app_theme.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/features/auth/data/auth_flow.dart';
import 'package:mess_demo_apk1/features/auth/data/user_data_reset.dart';

class MesswalaApp extends StatefulWidget {
  const MesswalaApp({super.key});

  @override
  State<MesswalaApp> createState() => _MesswalaAppState();
}

class _MesswalaAppState extends State<MesswalaApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<String>? _sessionExpiredSubscription;

  @override
  void initState() {
    super.initState();
    // When the session ends on its own (refresh failed, account locked) from any screen,
    // return to sign-in and say why.
    _sessionExpiredSubscription = AuthSession.instance.onSessionExpired.listen(
      _onSessionExpired,
    );
  }

  @override
  void dispose() {
    _sessionExpiredSubscription?.cancel();
    super.dispose();
  }

  Future<void> _onSessionExpired(String message) async {
    if (!mounted) {
      await AuthFlow.clearLocalSession();
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    await AuthFlow.clearLocalSession();
    if (!mounted) return;

    final localizations = AppLocalizations(
      container.read(selectedLanguageProvider),
    );
    final text = message == AuthSession.defaultExpiredMessage
        ? localizations.text('auth.sessionExpired')
        : message;

    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      RouteConstants.signIn,
      (route) => false,
      arguments: text,
    );
    // The signed-in screens are gone: forget what was cached for the old account.
    resetUserData(container);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Messwala',
      theme: AppTheme.light,
      // The startup screen decides between welcome (no session) and automatic sign-in.
      initialRoute: RouteConstants.startup,
      onGenerateRoute: AppRouter.onGenerateRoute,
      // Keep the layout safe on phones where the user has set a very large
      // system font size: respect their preference, but cap the scale so
      // fixed-height buttons / icon chips can't overflow.
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(maxScaleFactor: 1.3),
          ),
          child: child!,
        );
      },
    );
  }
}
