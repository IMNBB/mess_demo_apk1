import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/utils/validators.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/fields/password_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/auth/data/auth_flow.dart';
import 'package:mess_demo_apk1/features/auth/data/signup_api.dart';
import 'package:mess_demo_apk1/features/auth/data/signup_form_request.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/account_type_card.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/auth_footer_action.dart';
import 'package:mess_demo_apk1/features/auth/presentation/widgets/auth_header.dart';

enum _AccountType { customer, owner }

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  _AccountType _accountType = _AccountType.customer;
  bool _isSubmitting = false;
  String? _signUpError;

  /// First server message per field (from a 422), shown under that field.
  Map<String, String> _serverFieldErrors = {};

  static const _formFields = {'first_name', 'last_name', 'email', 'password'};

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Old server messages must not block a new attempt.
    setState(() => _serverFieldErrors = {});
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final localizations = AppLocalizations(ref.read(selectedLanguageProvider));
    final request = SignUpRequest(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      accountType: _accountType == _AccountType.owner ? 'owner' : 'customer',
    );

    setState(() {
      _isSubmitting = true;
      _signUpError = null;
    });

    try {
      final response = await const SignUpApiService().signUp(request);
      final destination = await AuthFlow.completeSignIn(response);
      if (!mounted) return;

      if (destination == null) {
        setState(() {
          _signUpError = localizations.text('auth.adminNotSupported');
        });
        return;
      }

      Navigator.of(context).pushNamedAndRemoveUntil(
        destination.routeName,
        (route) => false,
        arguments: destination.arguments,
      );
    } catch (error) {
      if (!mounted) return;
      _showSignUpError(error, localizations);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSignUpError(Object error, AppLocalizations localizations) {
    if (error is ApiException && error.statusCode == 409) {
      setState(() {
        _serverFieldErrors = {'email': localizations.text('auth.emailExists')};
      });
      _formKey.currentState?.validate();
      return;
    }

    if (error is ApiException &&
        error.statusCode == 422 &&
        error.fieldErrors.keys.any(_formFields.contains)) {
      // Show each server message under the field it belongs to.
      setState(() {
        _serverFieldErrors = {
          for (final entry in error.fieldErrors.entries)
            if (_formFields.contains(entry.key)) entry.key: entry.value,
        };
      });
      _formKey.currentState?.validate();
      return;
    }

    setState(() {
      _signUpError = apiErrorText(error, localizations);
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);

    return AppScaffold(
      showBackButton: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 52),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeader(
                title: localizations.text('auth.signUpTitle'),
                subtitle: localizations.text('auth.signUpSubtitle'),
              ),
              const SizedBox(height: 28),
              Text(
                localizations.text('auth.accountTypeTitle'),
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              AccountTypeCard(
                icon: Icons.restaurant_menu_rounded,
                title: localizations.text('auth.customerAccountTitle'),
                subtitle: localizations.text('auth.customerAccountSubtitle'),
                isSelected: _accountType == _AccountType.customer,
                onTap: () =>
                    setState(() => _accountType = _AccountType.customer),
              ),
              const SizedBox(height: 10),
              AccountTypeCard(
                icon: Icons.storefront_rounded,
                title: localizations.text('auth.ownerAccountTitle'),
                subtitle: localizations.text('auth.ownerAccountSubtitle'),
                isSelected: _accountType == _AccountType.owner,
                onTap: () => setState(() => _accountType = _AccountType.owner),
              ),
              const SizedBox(height: 22),
              AppTextField(
                controller: _firstNameController,
                label: localizations.text('auth.firstName'),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
                validator: (value) =>
                    Validators.accountName(
                      value: value,
                      requiredMessage: localizations.text(
                        'validation.firstNameRequired',
                      ),
                      invalidMessage: localizations.text(
                        'validation.accountNameInvalid',
                      ),
                      longMessage: localizations.text('validation.accountNameLong'),
                    ) ??
                    _serverFieldErrors['first_name'],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _lastNameController,
                label: localizations.text('auth.lastName'),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.familyName],
                validator: (value) =>
                    Validators.accountName(
                      value: value,
                      requiredMessage: localizations.text(
                        'validation.lastNameRequired',
                      ),
                      invalidMessage: localizations.text(
                        'validation.accountNameInvalid',
                      ),
                      longMessage: localizations.text('validation.accountNameLong'),
                    ) ??
                    _serverFieldErrors['last_name'],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _emailController,
                label: localizations.text('auth.email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (value) =>
                    Validators.email(
                      value: value,
                      requiredMessage: localizations.text(
                        'validation.emailRequired',
                      ),
                      invalidMessage: localizations.text(
                        'validation.emailInvalid',
                      ),
                    ) ??
                    _serverFieldErrors['email'],
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _passwordController,
                label: localizations.text('auth.password'),
                validator: (value) =>
                    Validators.password(
                      value: value,
                      requiredMessage: localizations.text(
                        'validation.passwordRequired',
                      ),
                      shortMessage: localizations.text(
                        'validation.passwordShort',
                      ),
                      weakMessage: localizations.text(
                        'validation.passwordWeak',
                      ),
                    ) ??
                    _serverFieldErrors['password'],
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: _isSubmitting
                    ? localizations.text('common.continue')
                    : localizations.text('auth.signUpButton'),
                icon: _isSubmitting
                    ? Icons.hourglass_top_rounded
                    : Icons.person_add_alt_1_rounded,
                onPressed: _isSubmitting ? null : _submit,
              ),
              if (_signUpError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _signUpError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              AuthFooterAction(
                message: localizations.text('auth.hasAccount'),
                actionLabel: localizations.text('auth.goToSignIn'),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(RouteConstants.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
