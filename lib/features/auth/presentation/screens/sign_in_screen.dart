import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/auth/local_auth.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/utils/validators.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/fields/password_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/auth/data/demo_login_profiles.dart';
import 'package:mess_demo_apk1/features/auth/data/login_api.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_request.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/auth_footer_action.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/auth_header.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/demo_login_card.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _loginError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final request = LoginRequest(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    try {
      final response = await const AuthApiService().login(request);

      AuthSession.instance.setAccessToken(response.accessToken);
      await _saveLoginProfile(response);
      await AppPreferences.instance.saveBool(
        key: AppPreferences.keyIsLoggedIn,
        value: true,
      );

      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        _routeAfterLogin(response.startupFlags),
        (route) => false,
        arguments: _routeArgumentsAfterLogin(response.startupFlags),
      );
    } catch (error) {
      final profile = DemoLoginProfile.findByCredentials(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (profile != null) {
        await profile.saveToPreferences();
        if (!mounted) {
          return;
        }
        Navigator.of(context).pushNamedAndRemoveUntil(
          profile.routeName,
          (route) => false,
          arguments: profile.formInitialStep,
        );
        return;
      }

      setState(() {
        _loginError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _saveLoginProfile(LoginResponse response) async {
    final prefs = AppPreferences.instance;
    await prefs.saveInt(
      key: AppPreferences.keyUserId,
      value: response.user.userId,
    );
    await prefs.saveString(
      key: AppPreferences.keyEmail,
      value: response.user.email,
    );
    await prefs.saveString(
      key: AppPreferences.keyFirstName,
      value: response.user.firstName,
    );
    await prefs.saveString(
      key: AppPreferences.keyLastName,
      value: response.user.lastName,
    );
    await prefs.saveString(
      key: AppPreferences.keyUserRole,
      value: response.user.role,
    );
  }

  String _routeAfterLogin(StartupFlags flags) {
    if (flags.hasOwnerDraft) {
      return RouteConstants.addMessForm;
    }

    if (flags.hasMess) {
      if (flags.messVerificationStatus == 'verified') {
        return RouteConstants.ownerDashboard;
      }
      if (flags.messVerificationStatus == 'rejected') {
        return RouteConstants.messRejected;
      }
      return RouteConstants.messReview;
    }

    if (!flags.customerFormCompleted) {
      return RouteConstants.customerForm;
    }
    if (flags.activeMembershipCount > 0) {
      return RouteConstants.customerDashboard;
    }
    if (flags.pendingRequestCount > 0) {
      return RouteConstants.joinRequestPending;
    }
    return RouteConstants.joinMessStart;
  }

  int? _routeArgumentsAfterLogin(StartupFlags flags) {
    if (!flags.hasOwnerDraft) {
      return null;
    }
    return switch (flags.ownerDraftStep) {
      'service_options' => 1,
      'timings' => 2,
      'packages' => 3,
      'review' => 4,
      _ => 0,
    };
  }

  void _fillDemoAccount(DemoLoginProfile profile) {
    _emailController.text = profile.email;
    _passwordController.text = profile.password;
    setState(() {
      _loginError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);

    return AppScaffold(
      child: Padding(
        padding: const EdgeInsets.only(top: 36),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeader(
                title: localizations.text('auth.signInTitle'),
                subtitle: localizations.text('auth.signInSubtitle'),
              ),
              const SizedBox(height: 28),
              AppTextField(
                controller: _emailController,
                label: localizations.text('auth.email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (value) => Validators.email(
                  value: value,
                  requiredMessage: localizations.text(
                    'validation.emailRequired',
                  ),
                  invalidMessage: localizations.text('validation.emailInvalid'),
                ),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _passwordController,
                label: localizations.text('auth.password'),
                validator: (value) => Validators.password(
                  value: value,
                  requiredMessage: localizations.text(
                    'validation.passwordRequired',
                  ),
                  shortMessage: localizations.text('validation.passwordShort'),
                  weakMessage: localizations.text('validation.passwordWeak'),
                ),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: localizations.text('auth.signInButton'),
                icon: Icons.login_rounded,
                onPressed: _submit,
              ),
              if (_loginError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _loginError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              AuthFooterAction(
                message: localizations.text('auth.noAccount'),
                actionLabel: localizations.text('auth.goToSignUp'),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(RouteConstants.signUp),
              ),
              // const SizedBox(height: 24),
              // Text(
              //   'Demo accounts',
              //   style: Theme.of(
              //     context,
              //   ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              // ),
              // const SizedBox(height: 10),
              // for (final profile in DemoLoginProfile.profiles) ...[
              //   DemoLoginCard(
              //     profile: profile,
              //     onTap: () => _fillDemoAccount(profile),
              //   ),
              //   const SizedBox(height: 10),
              // ],
            ],
          ),
        ),
      ),
    );
  }
}
