import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/secondary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_api.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';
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

  final Set<int> _selectedMeals = {};
  final Set<int> _selectedFoodTypes = {};
  final Set<int> _selectedServiceTypes = {};
  final Map<int, _MealTiming> _timings = {};
  final Map<int, _MealPackageConfig> _packageConfigs = {};

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 4);
    if (_step > 0) {
      _loadDemoDraftData();
    }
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
              if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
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
            _ChoiceTile(
              label: localizations.text('meal.breakfast'),
              selected: _selectedMeals.contains(1),
              onTap: () => _toggleMeal(1),
            ),
            _ChoiceTile(
              label: localizations.text('meal.lunch'),
              selected: _selectedMeals.contains(2),
              onTap: () => _toggleMeal(2),
            ),
            _ChoiceTile(
              label: localizations.text('meal.dinner'),
              selected: _selectedMeals.contains(3),
              onTap: () => _toggleMeal(3),
            ),
          ],
        ),
        _ChoiceGroup(
          title: localizations.text('addMess.options.foodType'),
          children: [
            _ChoiceTile(
              label: localizations.text('food.veg'),
              selected: _selectedFoodTypes.contains(0),
              onTap: () => _toggleSet(_selectedFoodTypes, 0),
            ),
            _ChoiceTile(
              label: localizations.text('food.nonVeg'),
              selected: _selectedFoodTypes.contains(1),
              onTap: () => _toggleSet(_selectedFoodTypes, 1),
            ),
          ],
        ),
        _ChoiceGroup(
          title: localizations.text('addMess.options.serviceType'),
          children: [
            _ChoiceTile(
              label: localizations.text('service.dineIn'),
              selected: _selectedServiceTypes.contains(1),
              onTap: () => _toggleSet(_selectedServiceTypes, 1),
            ),
            _ChoiceTile(
              label: localizations.text('service.delivery'),
              selected: _selectedServiceTypes.contains(2),
              onTap: () => _toggleSet(_selectedServiceTypes, 2),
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
          _TimingCard(
            mealLabel: _mealLabel(localizations, mealId),
            timing: _timings.putIfAbsent(mealId, _MealTiming.new),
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
          _PackageCard(
            mealLabel: _mealLabel(localizations, mealId),
            config: _packageConfigs.putIfAbsent(
              mealId,
              () => _MealPackageConfig(),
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
      ],
    );
  }

  Widget _buildReviewStep(AppLocalizations localizations) {
    final mealLabels = _selectedMeals
        .map((id) => _mealLabel(localizations, id))
        .join(', ');
    final foodLabels = _selectedFoodTypes
        .map(
          (id) => id == 0
              ? localizations.text('food.veg')
              : localizations.text('food.nonVeg'),
        )
        .join(', ');
    final serviceLabels = _selectedServiceTypes
        .map(
          (id) => id == 1
              ? localizations.text('service.dineIn')
              : localizations.text('service.delivery'),
        )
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
            return FlexiblePackageConfigRequest(foodServiceId: entry.key);
          })
          .toList(),
    );
  }

  List<int> _selectedPackageTypeIds() {
    final hasMonthly = _packageConfigs.values.any((config) => config.monthly);
    final hasFlexible = _packageConfigs.values.any((config) => config.flexible);

    return [if (hasMonthly) 1, if (hasFlexible) 2];
  }

  Future<bool> _saveBasicStep() async {
    try {
      final request = _buildBasicDraftRequest();
      await const AddMessFormApiService().saveBasic(request);
      return true;
    } catch (error) {
      setState(() {
        _stepError = error.toString().replaceFirst('Exception: ', '');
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
        _stepError = error.toString().replaceFirst('Exception: ', '');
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
        _stepError = error.toString().replaceFirst('Exception: ', '');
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
        _stepError = error.toString().replaceFirst('Exception: ', '');
      });
      return false;
    }
  }

  Future<bool> _submitReviewStep() async {
    try {
      await const AddMessFormApiService().submitDraftForReview();
      if (!mounted) {
        return true;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(RouteConstants.messReview, (route) => false);
      return true;
    } catch (error) {
      setState(() {
        _stepError = error.toString().replaceFirst('Exception: ', '');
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
          if (!_isBefore(timing.start!, timing.end!)) {
            return _showStepError(
              localizations.text('addMess.validation.timingInvalid'),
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
        var hasAnyPackage = false;
        for (final mealId in _selectedMeals) {
          final config = _packageConfigs[mealId] ?? _MealPackageConfig();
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
      } else {
        _selectedMeals.add(mealId);
        _timings[mealId] = _MealTiming();
        _packageConfigs[mealId] = _MealPackageConfig();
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
      final timing = _timings.putIfAbsent(mealId, _MealTiming.new);
      isStart ? timing.start = picked : timing.end = picked;
    });
  }

  String _mealLabel(AppLocalizations localizations, int mealId) {
    return switch (mealId) {
      1 => localizations.text('meal.breakfast'),
      2 => localizations.text('meal.lunch'),
      _ => localizations.text('meal.dinner'),
    };
  }

  String _reviewMeal(AppLocalizations localizations, int mealId) {
    final timing = _timings[mealId]!;
    final config = _packageConfigs[mealId] ?? _MealPackageConfig();
    final packages = [
      if (config.monthly) localizations.text('addMess.packages.monthly'),
      if (config.flexible) localizations.text('addMess.packages.flexible'),
    ].join(', ');
    final offDays = timing.offDays.isEmpty
        ? localizations.text('addMess.review.noOffDay')
        : timing.offDays.join(', ');
    return '${_formatTime(timing.start)} - ${_formatTime(timing.end)} | $packages | $offDays';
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

  bool _isBefore(TimeOfDay start, TimeOfDay end) {
    return start.hour * 60 + start.minute < end.hour * 60 + end.minute;
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) {
      return '--:--';
    }
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _loadDemoDraftData() {
    _messNameController.text = 'Suresh Home Mess';
    _phoneController.text = '9876543210';
    _addressController.text = 'Near Bus Stand, Shivaji Nagar';
    _cityController.text = 'Pune';
    _pincodeController.text = '411001';
    _descriptionController.text = 'Home style meals';

    _selectedMeals.addAll({1, 2});
    _selectedFoodTypes.add(0);
    _selectedServiceTypes.addAll({1, 2});

    _timings[1] = _MealTiming()
      ..start = const TimeOfDay(hour: 8, minute: 0)
      ..end = const TimeOfDay(hour: 10, minute: 0);
    _timings[2] = _MealTiming()
      ..start = const TimeOfDay(hour: 12, minute: 30)
      ..end = const TimeOfDay(hour: 14, minute: 30);

    _packageConfigs[1] = _MealPackageConfig()
      ..monthly = true
      ..monthlyCoins = 30;
    _packageConfigs[2] = _MealPackageConfig()
      ..monthly = true
      ..flexible = true
      ..monthlyCoins = 30;
  }
}

class _MealTiming {
  TimeOfDay? start;
  TimeOfDay? end;
  final Set<String> offDays = {};
}

class _MealPackageConfig {
  bool monthly = false;
  bool flexible = false;
  int monthlyCoins = 30;
  bool carryForward = false;
  int carryForwardPoints = 0;
  bool extendable = false;
  int extendedDays = 0;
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

class _TimingCard extends StatelessWidget {
  const _TimingCard({
    required this.mealLabel,
    required this.timing,
    required this.startLabel,
    required this.endLabel,
    required this.selectLabel,
    required this.closedDaysTitle,
    required this.closedDaysSubtitle,
    required this.dayLabel,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onToggleOffDay,
  });

  final String mealLabel;
  final _MealTiming timing;
  final String startLabel;
  final String endLabel;
  final String selectLabel;
  final String closedDaysTitle;
  final String closedDaysSubtitle;
  final String Function(String day) dayLabel;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<String> onToggleOffDay;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(mealLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TimeButton(
                  label: startLabel,
                  value: _format(timing.start, selectLabel),
                  onTap: onPickStart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TimeButton(
                  label: endLabel,
                  value: _format(timing.end, selectLabel),
                  onTap: onPickEnd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            closedDaysTitle,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            closedDaysSubtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _weekDays.map((day) {
              final selected = timing.offDays.contains(day);
              return FilterChip(
                label: Text(dayLabel(day)),
                selected: selected,
                onSelected: (_) => onToggleOffDay(day),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  static String _format(TimeOfDay? time, String selectLabel) {
    if (time == null) return selectLabel;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatefulWidget {
  const _PackageCard({
    required this.mealLabel,
    required this.config,
    required this.monthlyLabel,
    required this.flexibleLabel,
    required this.monthlyCoinsLabel,
    required this.carryForwardLabel,
    required this.carryForwardLimitLabel,
    required this.extendableLabel,
    required this.extendedDaysLabel,
    required this.onChanged,
  });

  final String mealLabel;
  final _MealPackageConfig config;
  final String monthlyLabel;
  final String flexibleLabel;
  final String monthlyCoinsLabel;
  final String carryForwardLabel;
  final String carryForwardLimitLabel;
  final String extendableLabel;
  final String extendedDaysLabel;
  final VoidCallback onChanged;

  @override
  State<_PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<_PackageCard> {
  late final TextEditingController _coinsController;
  late final TextEditingController _carryController;
  late final TextEditingController _daysController;

  @override
  void initState() {
    super.initState();
    _coinsController = TextEditingController(
      text: widget.config.monthlyCoins.toString(),
    );
    _carryController = TextEditingController(
      text: widget.config.carryForwardPoints.toString(),
    );
    _daysController = TextEditingController(
      text: widget.config.extendedDays.toString(),
    );
  }

  @override
  void dispose() {
    _coinsController.dispose();
    _carryController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.mealLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(widget.monthlyLabel),
            value: config.monthly,
            onChanged: (value) => _update(() => config.monthly = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(widget.flexibleLabel),
            value: config.flexible,
            onChanged: (value) => _update(() => config.flexible = value),
          ),
          if (config.monthly) ...[
            TextField(
              controller: _coinsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: widget.monthlyCoinsLabel),
              onChanged: (value) =>
                  config.monthlyCoins = int.tryParse(value) ?? 0,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.carryForwardLabel),
              value: config.carryForward,
              onChanged: (value) => _update(() {
                config.carryForward = value;
                if (!value) {
                  config.carryForwardPoints = 0;
                  _carryController.text = '0';
                }
              }),
            ),
            if (config.carryForward)
              TextField(
                controller: _carryController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.carryForwardLimitLabel,
                ),
                onChanged: (value) =>
                    config.carryForwardPoints = int.tryParse(value) ?? 0,
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.extendableLabel),
              value: config.extendable,
              onChanged: (value) => _update(() {
                config.extendable = value;
                if (!value) {
                  config.extendedDays = 0;
                  _daysController.text = '0';
                }
              }),
            ),
            if (config.extendable)
              TextField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.extendedDaysLabel,
                ),
                onChanged: (value) =>
                    config.extendedDays = int.tryParse(value) ?? 0,
              ),
          ],
        ],
      ),
    );
  }

  void _update(VoidCallback update) {
    setState(update);
    widget.onChanged();
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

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
      ),
      child: child,
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _Panel(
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

const _weekDays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];
