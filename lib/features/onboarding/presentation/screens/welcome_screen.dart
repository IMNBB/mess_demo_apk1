import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/onboarding/presentation/widgets/language_selector.dart';
import 'package:mess_demo_apk1/features/onboarding/presentation/widgets/welcome_actions.dart';
import 'package:mess_demo_apk1/features/onboarding/presentation/widgets/welcome_header.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Riverpod concept: ref.watch
    // This screen watches selected language so the text changes immediately
    // when the user selects Hindi, Marathi, or English.
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);

    return AppScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: LanguageSelector(
              label: localizations.text('welcome.language'),
            ),
          ),
          const SizedBox(height: 56),
          WelcomeHeader(
            title: localizations.text('welcome.title'),
            subtitle: localizations.text('welcome.subtitle'),
          ),
          const SizedBox(height: 56),
          WelcomeActions(
            signInLabel: localizations.text('welcome.signIn'),
            signUpLabel: localizations.text('welcome.signUp'),
            onSignIn: () =>
                Navigator.of(context).pushNamed(RouteConstants.signIn),
            onSignUp: () =>
                Navigator.of(context).pushNamed(RouteConstants.signUp),
          ),
        ],
      ),
    );
  }
}
