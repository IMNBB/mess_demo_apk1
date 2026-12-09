import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/utils/validators.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_api.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_request.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_profile.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.opensFromApp = false});

  /// True when the screen is opened from inside the app (edit profile, or from a request
  /// that needs the profile): saving then goes back to the previous screen with `true`.
  /// False (onboarding): saving continues to the mess search, as before.
  final bool opensFromApp;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _hometownController = TextEditingController();
  final _favouriteDishController = TextEditingController();
  final _birthDateController = TextEditingController();

  DateTime? _birthDate;
  String? _selectedHomeState;
  bool _isSubmitting = false;
  String? _submitError;
  String? _phoneServerError; // the 409 'Phone number is already used...' message

  CustomerProfile? _existing; // null = no profile yet (POST), else PATCH
  bool _loadingProfile = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    // Typing in the phone field clears the server's 'already used' message.
    _phoneController.addListener(() {
      if (_phoneServerError != null && mounted) {
        setState(() => _phoneServerError = null);
      }
    });
    _loadProfile();
  }

  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  Future<void> _loadProfile() async {
    setState(() {
      _loadingProfile = true;
      _loadError = null;
    });
    try {
      final profile = await const CustomerFormApiService().fetch();
      if (!mounted) return;
      setState(() {
        _existing = profile;
        if (profile == null) {
          // First time (onboarding): the name typed at sign-up, saved in the app
          // preferences by the register/login step, is filled in (still editable).
          final prefs = AppPreferences.instance;
          _firstNameController.text =
              prefs.readString(key: AppPreferences.keyFirstName) ?? '';
          _lastNameController.text =
              prefs.readString(key: AppPreferences.keyLastName) ?? '';
        }
        if (profile != null) {
          _firstNameController.text = profile.firstName;
          _lastNameController.text = profile.lastName;
          _phoneController.text = profile.phone;
          _hometownController.text = profile.hometown;
          _selectedHomeState = profile.hometown;
          _favouriteDishController.text = profile.favouriteDish;
          _birthDate = DateTime.tryParse(profile.birthDate);
          if (_birthDate != null) {
            _birthDateController.text = _formatDate(_birthDate!);
          }
        }
        _loadingProfile = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = apiErrorText(error, _l);
        _loadingProfile = false;
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _hometownController.dispose();
    _favouriteDishController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate(AppLocalizations localizations) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day - 1),
      helpText: localizations.text('customerForm.birthDatePickerTitle'),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _birthDate = picked;
      _birthDateController.text = _formatDate(picked);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final birthDate = _birthDate;
    if (birthDate == null) {
      return;
    }

    // The phone is sent exactly as typed (digits only, no trimming).
    final values = <String, String>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'phone': _phoneController.text,
      'hometown': _hometownController.text.trim(),
      'favourite_dish': _collapseSpaces(_favouriteDishController.text),
      'birth_date': birthDate.toIso8601String().split('T').first,
    };

    try {
      setState(() {
        _isSubmitting = true;
        _submitError = null;
        _phoneServerError = null;
      });

      final existing = _existing;
      if (existing == null) {
        await const CustomerFormApiService().submit(
          CustomerFormRequest(
            firstName: values['first_name']!,
            lastName: values['last_name']!,
            phoneNumber: values['phone']!,
            hometown: values['hometown']!,
            favouriteDish: values['favourite_dish']!,
            birthDate: values['birth_date']!,
          ),
        );
      } else {
        // Only the changed fields, never a null.
        final old = <String, String>{
          'first_name': existing.firstName,
          'last_name': existing.lastName,
          'phone': existing.phone,
          'hometown': existing.hometown,
          'favourite_dish': existing.favouriteDish,
          'birth_date': existing.birthDate,
        };
        final changed = <String, dynamic>{
          for (final entry in values.entries)
            if (entry.value != old[entry.key]) entry.key: entry.value,
        };
        if (changed.isEmpty) {
          setState(() => _submitError = _l.text('customerForm.noChanges'));
          return;
        }
        await const CustomerFormApiService().update(changed);
      }
      await _saveSuccessfulSubmitLocally();

      if (!mounted) {
        return;
      }
      if (widget.opensFromApp) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          RouteConstants.customerDashboard,
          (route) => false,
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (error is ApiException &&
          error.statusCode == 409 &&
          error.message.toLowerCase().contains('phone')) {
        // Shown under the phone field.
        setState(() => _phoneServerError = error.message);
        _formKey.currentState?.validate();
      } else {
        setState(() => _submitError = apiErrorText(error, _l));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _saveSuccessfulSubmitLocally() async {
    final prefs = AppPreferences.instance;
    await prefs.saveString(
      key: AppPreferences.keyFirstName,
      value: _firstNameController.text.trim(),
    );
    await prefs.saveString(
      key: AppPreferences.keyLastName,
      value: _lastNameController.text.trim(),
    );
    await prefs.saveString(
      key: AppPreferences.keyCustomerPhone,
      value: _phoneController.text,
    );
    await prefs.saveString(
      key: AppPreferences.keyCustomerHometown,
      value: _hometownController.text.trim(),
    );
    await prefs.saveString(
      key: AppPreferences.keyCustomerFavouriteDish,
      value: _favouriteDishController.text.trim(),
    );
    await prefs.saveString(
      key: AppPreferences.keyCustomerBirthDate,
      value: _birthDateController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: widget.opensFromApp,
      child: AppScaffold(
        showSignOut: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 36),
          child: _loadingProfile
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? Column(
                  children: [
                    Text(
                      _loadError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadProfile,
                      child: Text(localizations.text('common.retry')),
                    ),
                  ],
                )
              : Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Icon(
                    Icons.assignment_ind_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  localizations.text('customerForm.title'),
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.text('customerForm.subtitle'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                _FormPanel(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _firstNameController,
                        label: localizations.text('auth.firstName'),
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.givenName],
                        validator: (value) => Validators.accountName(
                          value: value,
                          requiredMessage: localizations.text(
                            'validation.firstNameRequired',
                          ),
                          invalidMessage: localizations.text(
                            'validation.accountNameInvalid',
                          ),
                          longMessage: localizations.text(
                            'validation.accountNameLong',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _lastNameController,
                        label: localizations.text('auth.lastName'),
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.familyName],
                        validator: (value) => Validators.accountName(
                          value: value,
                          requiredMessage: localizations.text(
                            'validation.lastNameRequired',
                          ),
                          invalidMessage: localizations.text(
                            'validation.accountNameInvalid',
                          ),
                          longMessage: localizations.text(
                            'validation.accountNameLong',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _phoneController,
                        label: localizations.text('customerForm.phone'),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) =>
                            _phoneValidator(value, localizations) ??
                            _phoneServerError,
                      ),
                      const SizedBox(height: 14),
                      _StateDropdownField(
                        value: _selectedHomeState,
                        label: localizations.text('customerForm.hometown'),
                        states: [
                          ..._indianStatesAndUnionTerritories,
                          if (_selectedHomeState != null &&
                              !_indianStatesAndUnionTerritories.contains(
                                _selectedHomeState,
                              ))
                            _selectedHomeState!,
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedHomeState = value;
                            _hometownController.text = value ?? '';
                          });
                        },
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return localizations.text(
                              'customerForm.validation.hometownRequired',
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _favouriteDishController,
                        label: localizations.text('customerForm.favouriteDish'),
                        textInputAction: TextInputAction.next,
                        validator: (value) => _safeTextValidator(
                          value: value,
                          requiredMessage: localizations.text(
                            'customerForm.validation.favouriteDishRequired',
                          ),
                          invalidMessage: localizations.text(
                            'customerForm.validation.safeTextInvalid',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _BirthDateField(
                        controller: _birthDateController,
                        label: localizations.text('customerForm.birthDate'),
                        onTap: () => _pickBirthDate(localizations),
                        validator: (_) => _birthDate == null
                            ? localizations.text(
                                'customerForm.validation.birthDateRequired',
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (_submitError != null) ...[
                  Text(
                    _submitError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                PrimaryButton(
                  label: _isSubmitting
                      ? localizations.text('common.continue')
                      : _existing != null
                      ? localizations.text('customerForm.save')
                      : localizations.text('customerForm.submit'),
                  icon: _isSubmitting
                      ? Icons.hourglass_top_rounded
                      : Icons.search_rounded,
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _phoneValidator(String? value, AppLocalizations localizations) {
    // Exactly as typed: no trimming, ASCII digits only.
    final phone = value ?? '';
    if (phone.isEmpty) {
      return localizations.text('customerForm.validation.phoneRequired');
    }
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone)) {
      return localizations.text('customerForm.validation.phoneInvalid');
    }
    return null;
  }

  String? _safeTextValidator({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
  }) {
    // Letters of any language (and combining marks) and single spaces only: no digits,
    // no punctuation, no hyphen; 1-100 characters after trimming.
    final text = _collapseSpaces(value ?? '');
    if (text.isEmpty) {
      return requiredMessage;
    }
    if (text.runes.length > 100 ||
        !RegExp(r'^[\p{L}\p{M} ]+$', unicode: true).hasMatch(text) ||
        !RegExp(r'\p{L}', unicode: true).hasMatch(text)) {
      return invalidMessage;
    }
    return null;
  }

  String _collapseSpaces(String value) =>
      value.trim().replaceAll(RegExp(r' {2,}'), ' ');

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _FormPanel extends StatelessWidget {
  const _FormPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class _BirthDateField extends StatelessWidget {
  const _BirthDateField({
    required this.controller,
    required this.label,
    required this.onTap,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_month_rounded),
      ),
    );
  }
}

class _StateDropdownField extends StatelessWidget {
  const _StateDropdownField({
    required this.value,
    required this.label,
    required this.states,
    required this.onChanged,
    required this.validator,
  });

  final String? value;
  final String label;
  final List<String> states;
  final ValueChanged<String?> onChanged;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      decoration: InputDecoration(labelText: label),
      items: states
          .map(
            (state) => DropdownMenuItem<String>(
              value: state,
              child: Text(state, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

const List<String> _indianStatesAndUnionTerritories = [
  'Andhra Pradesh',
  'Arunachal Pradesh',
  'Assam',
  'Bihar',
  'Chhattisgarh',
  'Goa',
  'Gujarat',
  'Haryana',
  'Himachal Pradesh',
  'Jharkhand',
  'Karnataka',
  'Kerala',
  'Madhya Pradesh',
  'Maharashtra',
  'Manipur',
  'Meghalaya',
  'Mizoram',
  'Nagaland',
  'Odisha',
  'Punjab',
  'Rajasthan',
  'Sikkim',
  'Tamil Nadu',
  'Telangana',
  'Tripura',
  'Uttar Pradesh',
  'Uttarakhand',
  'West Bengal',
  'Andaman and Nicobar Islands',
  'Chandigarh',
  'Dadra and Nagar Haveli and Daman and Diu',
  'Delhi',
  'Jammu and Kashmir',
  'Ladakh',
  'Lakshadweep',
  'Puducherry',
];
