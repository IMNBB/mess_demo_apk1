import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/utils/validators.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_api.dart';
import 'package:mess_demo_apk1/features/customer_form/data/customer_form_request.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key});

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

    final request = CustomerFormRequest(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      hometown: _hometownController.text.trim(),
      favouriteDish: _favouriteDishController.text.trim(),
      birthDate: birthDate.toIso8601String().split('T').first,
    );

    try {
      setState(() {
        _isSubmitting = true;
        _submitError = null;
      });

      await const CustomerFormApiService().submit(request);
      await _saveSuccessfulSubmitLocally();

      if (!mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(RouteConstants.joinMessStart, (route) => false);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitError = error.toString().replaceFirst('Exception: ', '');
      });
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
      value: _phoneController.text.trim(),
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
      canPop: false,
      child: AppScaffold(
        showSignOut: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 36),
          child: Form(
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
                        validator: (value) => Validators.name(
                          value: value,
                          requiredMessage: localizations.text(
                            'validation.firstNameRequired',
                          ),
                          invalidMessage: localizations.text(
                            'validation.nameInvalid',
                          ),
                          shortMessage: localizations.text(
                            'validation.nameShort',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _lastNameController,
                        label: localizations.text('auth.lastName'),
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.familyName],
                        validator: (value) => Validators.name(
                          value: value,
                          requiredMessage: localizations.text(
                            'validation.lastNameRequired',
                          ),
                          invalidMessage: localizations.text(
                            'validation.nameInvalid',
                          ),
                          shortMessage: localizations.text(
                            'validation.nameShort',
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
                            _phoneValidator(value, localizations),
                      ),
                      const SizedBox(height: 14),
                      _StateDropdownField(
                        value: _selectedHomeState,
                        label: localizations.text('customerForm.hometown'),
                        states: _indianStatesAndUnionTerritories,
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
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return localizations.text('customerForm.validation.phoneRequired');
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      return localizations.text('customerForm.validation.phoneInvalid');
    }
    return null;
  }

  String? _safeTextValidator({
    required String? value,
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return requiredMessage;
    }
    if (text.length > 100 || !RegExp(r"^[A-Za-z0-9\s\-'.]+$").hasMatch(text)) {
      return invalidMessage;
    }
    return null;
  }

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
