import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_api.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';
import 'package:mess_demo_apk1/features/add_mess/data/get_add_mess_save_data.dart';
import 'package:mess_demo_apk1/features/add_mess/presentation/widgets/mess_form_widgets.dart';
import 'package:mess_demo_apk1/features/auth/data/post_auth_router.dart';
import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/combo/presentation/combo_editor.dart';
import 'package:mess_demo_apk1/features/onboarding/presentation/widgets/language_selector.dart';

class AddMessFormScreen extends ConsumerStatefulWidget {
  const AddMessFormScreen({this.initialStep = 0, super.key});

  final int initialStep;

  @override
  ConsumerState<AddMessFormScreen> createState() => _AddMessFormScreenState();
}

class _AddMessFormScreenState extends ConsumerState<AddMessFormScreen> {
  final _basicFormKey = GlobalKey<FormState>();
  final _messNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();

  late int _step;
  String? _stepError;
  bool _defaultCoinsWarningShown = false;
  bool _loadingDraft = false;

  // Meal, veg/non-veg and service ids and names, and the Monthly / Flexible package ids,
  // all come from GET /masters.
  Masters? _masters;

  final Set<int> _selectedMeals = {};
  final Set<int> _selectedFoodTypes = {};
  final Set<int> _selectedServiceTypes = {};
  final Map<int, MealTiming> _timings = {};
  final Map<int, MealPackageConfig> _packageConfigs = {};
  final List<ComboConfigInput> _combos = []; // combo packages (2 or more meals)

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 4);
    _loadingDraft = true;
    _loadSavedDraft();
  }

  @override
  void dispose() {
    _messNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);
    final mastersAsync = ref.watch(mastersProvider);
    _masters = mastersAsync.valueOrNull;

    return PopScope(
      canPop: false,
      child: AppScaffold(
        showSignOut: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: LanguageSelector(
                  label: localizations.text('welcome.language'),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                localizations.text('addMess.form.title'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                localizations.text('addMess.form.subtitle'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              _StepHeader(step: _step),
              const SizedBox(height: 18),
              if (mastersAsync.hasError && _masters == null)
                MastersErrorView(error: mastersAsync.error!)
              else if (_loadingDraft || _masters == null)
                const Center(child: CircularProgressIndicator())
              else
                _buildStep(localizations),
              if (_stepError != null) ...[
                const SizedBox(height: 14),
                Text(
                  _stepError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 26),
              Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: SecondaryButton(
                        label: localizations.text('common.back'),
                        icon: Icons.arrow_back_rounded,
                        onPressed: _previousStep,
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: _step == 4
                          ? localizations.text('addMess.review.submit')
                          : localizations.text('common.continue'),
                      icon: _step == 4
                          ? Icons.send_rounded
                          : Icons.arrow_forward_rounded,
                      onPressed: () => _nextStep(localizations),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(AppLocalizations localizations) {
    return switch (_step) {
      0 => _buildBasicStep(localizations),
      1 => _buildOptionsStep(localizations),
      2 => _buildTimingsStep(localizations),
      3 => _buildPackageStep(localizations),
      _ => _buildReviewStep(localizations),
    };
  }

  Widget _buildBasicStep(AppLocalizations localizations) {
    return Form(
      key: _basicFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(
            title: localizations.text('addMess.basic.title'),
            subtitle: localizations.text('addMess.basic.subtitle'),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _messNameController,
            label: localizations.text('addMess.basic.messName'),
            textInputAction: TextInputAction.next,
            validator: (value) => _requiredMin(
              value,
              localizations.text('addMess.validation.messNameRequired'),
              localizations.text('addMess.validation.messNameShort'),
              3,
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneController,
            label: localizations.text('addMess.basic.phone'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) {
                return localizations.text('addMess.validation.phoneRequired');
              }
              if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                return localizations.text('addMess.validation.phoneInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _addressController,
            label: localizations.text('addMess.basic.address'),
            textInputAction: TextInputAction.next,
            maxLines: 2,
            validator: (value) => _required(
              value,
              localizations.text('addMess.validation.addressRequired'),
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _cityController,
            label: localizations.text('addMess.basic.city'),
            textInputAction: TextInputAction.next,
            validator: (value) {
              final city = value?.trim() ?? '';
              if (city.isEmpty) {
                return localizations.text('addMess.validation.cityRequired');
              }
              if (!RegExp(r'^[A-Za-z0-9 -]+$').hasMatch(city)) {
                return localizations.text('addMess.validation.cityInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _pincodeController,
            label: localizations.text('addMess.basic.pincode'),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (value) {
              final pincode = value?.trim() ?? '';
              if (pincode.isEmpty) {
                return localizations.text('addMess.validation.pincodeRequired');
              }
              if (!RegExp(r'^[1-9]\d{5}$').hasMatch(pincode)) {
                return localizations.text('addMess.validation.pincodeInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _descriptionController,
            label: localizations.text('addMess.basic.description'),
            textInputAction: TextInputAction.done,
            maxLines: 3,
            validator: (value) => _required(
              value,
              localizations.text('addMess.validation.descriptionRequired'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsStep(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(
          title: localizations.text('addMess.options.title'),
          subtitle: localizations.text('addMess.options.subtitle'),
        ),
        const SizedBox(height: 16),
        _ChoiceGroup(
          title: localizations.text('addMess.options.meals'),
          children: [
            for (final meal in _masters!.foodTypes)
              _ChoiceTile(
                label: meal.name,
                selected: _selectedMeals.contains(meal.id),
                onTap: () => _toggleMeal(meal.id),
              ),
          ],
        ),
        _ChoiceGroup(
          title: localizations.text('addMess.options.foodType'),
          children: [
            for (final type in _masters!.offerableServiceTypes)
              _ChoiceTile(
                label: type.name,
                selected: _selectedFoodTypes.contains(type.id),
                onTap: () => _toggleSet(_selectedFoodTypes, type.id),
              ),
          ],
        ),
        _ChoiceGroup(
          title: localizations.text('addMess.options.serviceType'),
          children: [
            for (final service in _masters!.servicesOffered)
              _ChoiceTile(
                label: service.name,
                selected: _selectedServiceTypes.contains(service.id),
                onTap: () => _toggleSet(_selectedServiceTypes, service.id),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimingsStep(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(
          title: localizations.text('addMess.timings.title'),
          subtitle: localizations.text('addMess.timings.subtitle'),
        ),
        const SizedBox(height: 14),
        for (final mealId in _selectedMeals.toList()..sort()) ...[
          TimingCard(
            mealLabel: _mealLabel(localizations, mealId),
            timing: _timings.putIfAbsent(mealId, MealTiming.new),
            startLabel: localizations.text('addMess.timings.startTime'),
            endLabel: localizations.text('addMess.timings.endTime'),
            selectLabel: localizations.text('addMess.timings.selectTime'),
            closedDaysTitle: localizations.text(
              'addMess.timings.closedDaysTitle',
            ),
            closedDaysSubtitle: localizations.text(
              'addMess.timings.closedDaysSubtitle',
            ),
            dayLabel: (day) => localizations.text('day.$day'),
            closedLabel: localizations.text('offDays.closed'),
            openEveryDayLabel: localizations.text('offDays.none'),
            onPickStart: () => _pickTime(mealId, isStart: true),
            onPickEnd: () => _pickTime(mealId, isStart: false),
            onToggleOffDay: (day) => setState(() {
              final offDays = _timings[mealId]!.offDays;
              offDays.contains(day) ? offDays.remove(day) : offDays.add(day);
            }),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildPackageStep(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(
          title: localizations.text('addMess.packages.title'),
          subtitle: localizations.text('addMess.packages.subtitle'),
        ),
        const SizedBox(height: 14),
        for (final mealId in _selectedMeals.toList()..sort()) ...[
          PackageCard(
            mealLabel: _mealLabel(localizations, mealId),
            config: _packageConfigs.putIfAbsent(
              mealId,
              () => MealPackageConfig(),
            ),
            monthlyLabel: localizations.text('addMess.packages.monthlyPackage'),
            flexibleLabel: localizations.text(
              'addMess.packages.flexiblePackage',
            ),
            monthlyCoinsLabel: localizations.text(
              'addMess.packages.monthlyCoins',
            ),
            carryForwardLabel: localizations.text(
              'addMess.packages.carryForward',
            ),
            carryForwardLimitLabel: localizations.text(
              'addMess.packages.carryForwardLimit',
            ),
            extendableLabel: localizations.text('addMess.packages.extendable'),
            extendedDaysLabel: localizations.text(
              'addMess.packages.extendedDays',
            ),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
        ],
        ComboPackagesEditor(
          l: localizations,
          meals: [
            for (final meal in _masters?.foodTypes ?? const <MasterItem>[])
              if (_selectedMeals.contains(meal.id)) meal,
          ],
          combos: _combos,
          onChanged: () => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildReviewStep(AppLocalizations localizations) {
    final mealLabels = _selectedMeals
        .map((id) => _mealLabel(localizations, id))
        .join(', ');
    final foodLabels = _selectedFoodTypes
        .map((id) => _masters?.serviceTypeName(id) ?? '$id')
        .join(', ');
    final serviceLabels = _selectedServiceTypes
        .map((id) => _masters?.serviceOfferedName(id) ?? '$id')
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(
          title: localizations.text('addMess.review.title'),
          subtitle: localizations.text('addMess.review.subtitle'),
        ),
        const SizedBox(height: 14),
        _ReviewRow(
          label: localizations.text('addMess.basic.messName'),
          value: _messNameController.text,
        ),
        _ReviewRow(
          label: localizations.text('addMess.basic.phone'),
          value: _phoneController.text,
        ),
        _ReviewRow(
          label: localizations.text('addMess.basic.city'),
          value: _cityController.text,
        ),
        _ReviewRow(
          label: localizations.text('addMess.options.meals'),
          value: mealLabels,
        ),
        _ReviewRow(
          label: localizations.text('addMess.options.foodType'),
          value: foodLabels,
        ),
        _ReviewRow(
          label: localizations.text('addMess.options.serviceType'),
          value: serviceLabels,
        ),
        const SizedBox(height: 10),
        for (final mealId in _selectedMeals.toList()..sort())
          _ReviewRow(
            label: _mealLabel(localizations, mealId),
            value: _reviewMeal(localizations, mealId),
          ),
        for (final combo in _combos)
          _ReviewRow(
            label: localizations.text('combo.title'),
            value: _reviewCombo(localizations, combo),
          ),
      ],
    );
  }

  void _previousStep() {
    setState(() {
      _stepError = null;
      _step -= 1;
    });
  }

  AddMessBasicDraftRequest _buildBasicDraftRequest() {
    return AddMessBasicDraftRequest(
      messName: _messNameController.text.trim(),
      messAddress: _addressController.text.trim(),
      messDescription: _descriptionController.text.trim(),
      messPhone: _phoneController.text.trim(),
      messCity: _cityController.text.trim(),
      messPincode: _pincodeController.text.trim(),
    );
  }

  AddMessServiceOptionsDraftRequest _buildServiceOptionsDraftRequest() {
    return AddMessServiceOptionsDraftRequest(
      foodServiceId: _selectedMeals.toList(),
      foodVegNonVegTypeId: _selectedFoodTypes.toList(),
      foodServiceTypeId: _selectedServiceTypes.toList(),
    );
  }

  AddMessTimingsDraftRequest _buildTimingsDraftRequest() {
    return AddMessTimingsDraftRequest(
      serviceTimings: _timings.entries.map((entry) {
        final mealId = entry.key;
        final timing = entry.value;

        return AddMessTimingRequest(
          foodServiceId: mealId,
          startTime: _formatTime(timing.start),
          endTime: _formatTime(timing.end),
        );
      }).toList(),
      foodTypeOffDays: _timings.entries.expand((entry) {
        final mealId = entry.key;
        final timing = entry.value;

        return timing.offDays.map((day) {
          return AddMessOffDayRequest(foodServiceId: mealId, offDay: day);
        });
      }).toList(),
    );
  }

  AddMessPackagesDraftRequest _buildPackagesDraftRequest() {
    return AddMessPackagesDraftRequest(
      packageTypeId: _selectedPackageTypeIds(),
      monthlyPackagesConfig: _packageConfigs.entries
          .where((entry) => entry.value.monthly)
          .map((entry) {
            final config = entry.value;
            return MonthlyPackageConfigRequest(
              packageTypeId: _masters!.monthlyPackageId!,
              foodServiceId: entry.key,
              monthlyCoins: config.monthlyCoins,
              isCarryForward: config.carryForward,
              carryForwardLimit: config.carryForwardPoints,
              isExtendable: config.extendable,
              extendedDays: config.extendedDays,
            );
          })
          .toList(),
      flexiblePackagesConfig: _packageConfigs.entries
          .where((entry) => entry.value.flexible)
          .map((entry) {
            return FlexiblePackageConfigRequest(
              packageTypeId: _masters!.flexiblePackageId!,
              foodServiceId: entry.key,
            );
          })
          .toList(),
      comboConfigs: [
        for (final combo in _combos)
          if (_masters?.monthlyPackageId != null)
            combo.toJson(_masters!.monthlyPackageId!),
      ],
    );
  }

  List<int> _selectedPackageTypeIds() {
    final hasMonthly = _packageConfigs.values.any((config) => config.monthly);
    final hasFlexible = _packageConfigs.values.any((config) => config.flexible);

    final monthlyId = _masters?.monthlyPackageId;
    final flexibleId = _masters?.flexiblePackageId;

    return [
      if (hasMonthly && monthlyId != null) monthlyId,
      if (hasFlexible && flexibleId != null) flexibleId,
    ];
  }

  String _errorText(Object error) {
    return apiErrorText(error, AppLocalizations(ref.read(selectedLanguageProvider)));
  }

  /// Maps the backend `next_screen` name to an existing route.
  String _routeForNextScreen(String nextScreen) =>
      PostAuthRouter.routeForNextScreen(nextScreen);

  Future<bool> _saveBasicStep() async {
    try {
      final request = _buildBasicDraftRequest();
      await const AddMessFormApiService().saveBasic(request);
      return true;
    } catch (error) {
      setState(() {
        _stepError = _errorText(error);
      });
      return false;
    }
  }

  Future<bool> _saveServiceOptionsStep() async {
    try {
      final request = _buildServiceOptionsDraftRequest();
      await const AddMessFormApiService().saveServiceOptions(request);
      return true;
    } catch (error) {
      setState(() {
        _stepError = _errorText(error);
      });
      return false;
    }
  }

  Future<bool> _saveTimingsStep() async {
    try {
      final request = _buildTimingsDraftRequest();
      await const AddMessFormApiService().saveTimings(request);
      return true;
    } catch (error) {
      setState(() {
        _stepError = _errorText(error);
      });
      return false;
    }
  }

  Future<bool> _savePackagesStep() async {
    try {
      final request = _buildPackagesDraftRequest();
      await const AddMessFormApiService().savePackages(request);
      return true;
    } catch (error) {
      setState(() {
        _stepError = _errorText(error);
      });
      return false;
    }
  }

  Future<bool> _submitReviewStep() async {
    try {
      final result = await const AddMessFormApiService()
          .submitDraftForReview();
      if (!mounted) {
        return true;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        _routeForNextScreen(result.nextScreen),
        (route) => false,
      );
      return true;
    } catch (error) {
      setState(() {
        _stepError = _errorText(error);
      });
      return false;
    }
  }

  List<_AddMessStepAction> get _stepActions => [
    _AddMessStepAction(save: _saveBasicStep),
    _AddMessStepAction(save: _saveServiceOptionsStep),
    _AddMessStepAction(save: _saveTimingsStep),
    _AddMessStepAction(
      beforeSave: _confirmDefaultMonthlyCoinsIfNeeded,
      save: _savePackagesStep,
    ),
    _AddMessStepAction(save: _submitReviewStep, shouldMoveNext: false),
  ];

  Future<void> _nextStep(AppLocalizations localizations) async {
    setState(() => _stepError = null);
    if (_masters == null) {
      return;
    }
    if (!_validateCurrentStep(localizations)) {
      return;
    }

    final action = _stepActions[_step];
    final canSave = await action.beforeSave?.call(localizations) ?? true;
    if (!canSave) {
      return;
    }

    final saved = await action.save();
    if (!saved || !action.shouldMoveNext) {
      return;
    }

    setState(() => _step += 1);
  }

  bool _validateCurrentStep(AppLocalizations localizations) {
    switch (_step) {
      case 0:
        return _basicFormKey.currentState?.validate() ?? false;
      case 1:
        if (_selectedMeals.isEmpty) {
          return _showStepError(
            localizations.text('addMess.validation.mealRequired'),
          );
        }
        if (_selectedFoodTypes.isEmpty) {
          return _showStepError(
            localizations.text('addMess.validation.foodTypeRequired'),
          );
        }
        if (_selectedServiceTypes.isEmpty) {
          return _showStepError(
            localizations.text('addMess.validation.serviceTypeRequired'),
          );
        }
        return true;
      case 2:
        for (final mealId in _selectedMeals) {
          final timing = _timings[mealId];
          if (timing == null || timing.start == null || timing.end == null) {
            return _showStepError(
              localizations.text('addMess.validation.timingRequired'),
            );
          }
          if (timing.start == timing.end) {
            return _showStepError(
              localizations.text('addMess.validation.timingInvalid'),
            );
          }
          // A meal ends on the day it starts: it cannot run past midnight.
          if (endsBeforeStart(timing.start!, timing.end!)) {
            return _showStepError(
              localizations.text('addMess.validation.timingPastMidnight'),
            );
          }
          if (timing.offDays.length >= 7) {
            return _showStepError(
              localizations.text('addMess.validation.offDaysInvalid'),
            );
          }
        }
        return true;
      case 3:
        final anyMonthly = _packageConfigs.values.any((c) => c.monthly);
        final anyFlexible = _packageConfigs.values.any((c) => c.flexible);
        if ((anyMonthly && _masters?.monthlyPackageId == null) ||
            (anyFlexible && _masters?.flexiblePackageId == null)) {
          return _showStepError(
            'This package type is not available right now.',
          );
        }
        var hasAnyPackage = false;
        for (final mealId in _selectedMeals) {
          final config = _packageConfigs[mealId] ?? MealPackageConfig();
          if (config.monthly || config.flexible) {
            hasAnyPackage = true;
          }
          if (config.monthly) {
            if (config.monthlyCoins <= 0) {
              return _showStepError(
                localizations.text('addMess.validation.monthlyCoinsRequired'),
              );
            }
            if (config.carryForward && config.carryForwardPoints <= 0) {
              return _showStepError(
                localizations.text('addMess.validation.carryForwardRequired'),
              );
            }
            if (config.carryForward &&
                config.carryForwardPoints > config.monthlyCoins) {
              return _showStepError(
                localizations.text('addMess.validation.carryForwardTooHigh'),
              );
            }
            if (config.extendable && config.extendedDays <= 0) {
              return _showStepError(
                localizations.text('addMess.validation.extendedDaysRequired'),
              );
            }
          }
        }
        if (!hasAnyPackage) {
          return _showStepError(
            localizations.text('addMess.validation.packageRequired'),
          );
        }
        if (_combos.isNotEmpty) {
          // A combo needs the Monthly kind offered (a meal with a Monthly package).
          if (!anyMonthly || _masters?.monthlyPackageId == null) {
            return _showStepError(localizations.text('combo.err.needMonthly'));
          }
          for (final combo in _combos) {
            final key = comboProblemKey(combo);
            if (key != null) {
              return _showStepError(localizations.text(key));
            }
          }
        }
        return true;
      default:
        return true;
    }
  }

  bool _showStepError(String message) {
    setState(() => _stepError = message);
    return false;
  }

  bool _usesDefaultMonthlyCoins() {
    if (_defaultCoinsWarningShown) {
      return false;
    }
    return _packageConfigs.values.any(
      (config) => config.monthly && config.monthlyCoins == 30,
    );
  }

  Future<bool> _confirmDefaultMonthlyCoinsIfNeeded(
    AppLocalizations localizations,
  ) async {
    if (!_usesDefaultMonthlyCoins()) {
      return true;
    }

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.text('addMess.defaultCoins.title')),
        content: Text(localizations.text('addMess.defaultCoins.message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations.text('addMess.defaultCoins.edit')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations.text('addMess.defaultCoins.use')),
          ),
        ],
      ),
    );
    _defaultCoinsWarningShown = shouldContinue == true;
    return shouldContinue == true;
  }

  void _toggleMeal(int mealId) {
    setState(() {
      if (_selectedMeals.contains(mealId)) {
        _selectedMeals.remove(mealId);
        _timings.remove(mealId);
        _packageConfigs.remove(mealId);
        _combos.removeWhere((combo) => combo.mealIds.contains(mealId));
      } else {
        _selectedMeals.add(mealId);
        _timings[mealId] = MealTiming();
        _packageConfigs[mealId] = MealPackageConfig();
      }
    });
  }

  void _toggleSet(Set<int> set, int id) {
    setState(() => set.contains(id) ? set.remove(id) : set.add(id));
  }

  Future<void> _pickTime(int mealId, {required bool isStart}) async {
    final current = isStart ? _timings[mealId]?.start : _timings[mealId]?.end;
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      final timing = _timings.putIfAbsent(mealId, MealTiming.new);
      isStart ? timing.start = picked : timing.end = picked;
    });
  }

  String _mealLabel(AppLocalizations localizations, int mealId) {
    return _masters?.foodTypeName(mealId) ?? 'Meal $mealId';
  }

  String _reviewMeal(AppLocalizations localizations, int mealId) {
    final timing = _timings[mealId]!;
    final config = _packageConfigs[mealId] ?? MealPackageConfig();
    final packages = [
      if (config.monthly) localizations.text('addMess.packages.monthly'),
      if (config.flexible) localizations.text('addMess.packages.flexible'),
    ].join(', ');
    final offDays = timing.offDays.isEmpty
        ? localizations.text('addMess.review.noOffDay')
        : timing.offDays.join(', ');
    return '${_formatTime(timing.start)} - ${_formatTime(timing.end)} | $packages | $offDays';
  }

  String _reviewCombo(AppLocalizations localizations, ComboConfigInput combo) {
    final meals = comboMealsLabel(
      combo.sortedMealIds.map((id) => _mealLabel(localizations, id)),
    );
    final line = localizations
        .text('combo.line')
        .replaceAll('{coins}', '${combo.coins}')
        .replaceAll('{days}', '${combo.validityDays}');
    return '$meals | $line';
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  String? _requiredMin(
    String? value,
    String requiredMessage,
    String minMessage,
    int minLength,
  ) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return requiredMessage;
    }
    if (text.length < minLength) {
      return minMessage;
    }
    return null;
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) {
      return '--:--';
    }
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _loadSavedDraft() async {
    try {
      final draft = await const AddMessFormApiService().getDraft();
      if (!mounted) {
        return;
      }
      if (draft.draftStatus == 'submitted') {
        Navigator.of(context).pushNamedAndRemoveUntil(
          RouteConstants.messReview,
          (route) => false,
        );
        return;
      }
      setState(() {
        _applyDraft(draft);
        _loadingDraft = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _stepError = _errorText(error);
        _loadingDraft = false;
      });
    }
  }

  int? _asInt(Object? value) => value is int ? value : null;

  List<int> _intList(Object? value) {
    return value is List ? value.whereType<int>().toList() : <int>[];
  }

  TimeOfDay? _parseTime(Object? value) {
    if (value is! String) {
      return null;
    }
    final parts = value.split(':');
    if (parts.length < 2) {
      return null;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// Fills the wizard from the saved draft. Steps the owner never saved stay empty.
  void _applyDraft(AddMessDraft draft) {
    final basic = draft.basic;
    _messNameController.text = basic['name'] as String? ?? '';
    _phoneController.text = basic['phone'] as String? ?? '';
    _addressController.text = basic['address'] as String? ?? '';
    _cityController.text = basic['city'] as String? ?? '';
    _pincodeController.text = basic['pincode']?.toString() ?? '';
    _descriptionController.text = basic['description'] as String? ?? '';

    final options = draft.serviceOptions;
    _selectedMeals
      ..clear()
      ..addAll(_intList(options['food_type_id']));
    _selectedFoodTypes
      ..clear()
      ..addAll(
        _intList(options['service_type_id']).where(
          // A stale customer-only Both id from the draft is never restored.
          (id) =>
              _masters?.offerableServiceTypes.any((item) => item.id == id) ??
              true,
        ),
      );
    _selectedServiceTypes
      ..clear()
      ..addAll(_intList(options['service_offered_id']));

    _timings.clear();
    _packageConfigs.clear();
    for (final mealId in _selectedMeals) {
      _timings[mealId] = MealTiming();
      _packageConfigs[mealId] = MealPackageConfig();
    }

    final timings = draft.timings['timings'];
    if (timings is List) {
      for (final item in timings.whereType<Map<String, dynamic>>()) {
        final mealId = _asInt(item['food_type_id']);
        final timing = mealId == null ? null : _timings[mealId];
        if (timing != null) {
          timing.start = _parseTime(item['start_time']);
          timing.end = _parseTime(item['end_time']);
        }
      }
    }
    final offDays = draft.timings['off_days'];
    if (offDays is List) {
      for (final item in offDays.whereType<Map<String, dynamic>>()) {
        final mealId = _asInt(item['food_type_id']);
        final day = item['off_day'];
        final timing = mealId == null ? null : _timings[mealId];
        if (timing != null && day is String) {
          timing.offDays.add(day);
        }
      }
    }

    final monthly = draft.packages['monthly_configs'];
    if (monthly is List) {
      for (final item in monthly.whereType<Map<String, dynamic>>()) {
        final mealId = _asInt(item['food_type_id']);
        final config = mealId == null ? null : _packageConfigs[mealId];
        if (config != null) {
          config
            ..monthly = true
            ..monthlyCoins = _asInt(item['monthly_coins']) ?? config.monthlyCoins
            ..carryForward = item['is_carry_forward'] == true
            ..carryForwardPoints = _asInt(item['carry_forward_points']) ?? 0
            ..extendable = item['is_extendable'] == true
            ..extendedDays = _asInt(item['extended_days']) ?? 0;
        }
      }
    }
    // Saved combos; one whose meals are not all selected any more is left out.
    _combos
      ..clear()
      ..addAll(
        ComboConfigInput.listFrom(
          draft.packages['combo_configs'],
        ).where((combo) => _selectedMeals.containsAll(combo.mealIds)),
      );
    final flexible = draft.packages['flexible_configs'];
    if (flexible is List) {
      for (final item in flexible.whereType<Map<String, dynamic>>()) {
        final mealId = _asInt(item['food_type_id']);
        final config = mealId == null ? null : _packageConfigs[mealId];
        if (config != null) {
          config.flexible = true;
        }
      }
    }
  }
}

class _AddMessStepAction {
  const _AddMessStepAction({
    this.beforeSave,
    required this.save,
    this.shouldMoveNext = true,
  });

  final Future<bool> Function(AppLocalizations localizations)? beforeSave;
  final Future<bool> Function() save;
  final bool shouldMoveNext;
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final selected = index <= step;
        return Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.only(right: index == 4 ? 0 : 6),
            decoration: BoxDecoration(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06)
            : AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : AppColors.textMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}

