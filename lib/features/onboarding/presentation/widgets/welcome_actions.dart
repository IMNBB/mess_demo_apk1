import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';

class WelcomeActions extends StatelessWidget {
  const WelcomeActions({
    required this.signInLabel,
    required this.signUpLabel,
    required this.onSignIn,
    required this.onSignUp,
    super.key,
  });

  final String signInLabel;
  final String signUpLabel;
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(
          label: signInLabel,
          icon: Icons.login_rounded,
          onPressed: onSignIn,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: signUpLabel,
          icon: Icons.person_add_alt_1_rounded,
          onPressed: onSignUp,
        ),
      ],
    );
  }
}
