import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/app/app_router.dart';
import 'package:mess_demo_apk1/app/app_theme.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class MesswalaApp extends StatelessWidget {
  const MesswalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final wasLoggedIn =
        AppPreferences.instance.readBool(
          key: AppPreferences.keyIsLoggedIn,
          defaultValue: false,
        ) ??
        false;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Messwala',
      theme: AppTheme.light,
      initialRoute: wasLoggedIn
          ? RouteConstants.signIn
          : RouteConstants.welcome,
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
