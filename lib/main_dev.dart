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
    // This is the root container that stores all Riverpod providers for the app.
    // Without this, screens cannot read shared state like selected language.
    const ProviderScope(child: MesswalaApp()),
  );
}
