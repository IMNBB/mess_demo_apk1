import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/app/messwala_app.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.instance.init();
  await AuthSession.instance.load();

  runApp(
    // Riverpod concept: ProviderScope
    // Production also needs the same provider container so app-wide state works
    // the same way in debug, profile, and release builds.
    const ProviderScope(child: MesswalaApp()),
  );
}
