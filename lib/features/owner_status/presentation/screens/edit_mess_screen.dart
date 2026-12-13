import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/core/widgets/fields/app_text_field.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/add_mess/data/add_mess_form_request.dart';
import 'package:mess_demo_apk1/features/add_mess/presentation/widgets/mess_form_widgets.dart';
import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/combo/presentation/combo_editor.dart';
import 'package:mess_demo_apk1/features/owner_status/data/edit_mess_api.dart';
import 'package:mess_demo_apk1/features/owner_status/data/get_mess_api.dart';
import 'package:mess_demo_apk1/features/owner_status/data/owner_mess_out.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';

/// The state of one section's Save button and messages.
class _Section {
  bool saving = false;
  String? error;
  String? ok;
}

/// The section the edit screen scrolls to when it opens.
enum EditSection { basic, timings, offDays, packages }

/// Owner edit screen: basic details, timings, closed days and monthly packages. Each
/// section saves on its own. What the mess offers (meals, food types, services, package
/// kinds) is shown read-only.
class EditMessScreen extends ConsumerStatefulWidget {
  const EditMessScreen({super.key, this.section = EditSection.basic});

  final EditSection section;

  @override
  ConsumerState<EditMessScreen> createState() => _EditMessScreenState();
}

class _EditMessScreenState extends ConsumerState<EditMessScreen> {
  OwnerMessOut? _mess;
  String? _loadError;
  bool _loading = true;

  final _basicFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();

  final Map<int, MealTiming> _timings = {}; // start / end and off days per meal
  final Map<int, MealPackageConfig> _monthly = {};
  final List<ComboConfigInput> _combos = []; // combo packages, saved with the monthly section
  final _timingsKey = GlobalKey();
  final _offDaysKey = GlobalKey();
  final _packagesKey = GlobalKey();
  int _monthlyVersion = 0; // changes when the monthly cards must be rebuilt

  final _sections = <String, _Section>{
    'basic': _Section(),
    'timings': _Section(),
    'offDays': _Section(),
    'monthly': _Section(),
    'serviceTypes': _Section(),
  };

  final Set<int> _kinds = {}; // Veg (0) / Non-veg (1) switched on, edited locally

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  // ---------------------------------------------------------------- loading

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final mess = await const MessDetails().getMessDetails();
      if (!mounted) return;
      setState(() {
        _mess = mess;
        _fillBasic(mess);
        _fillTimings(mess);
        _fillOffDays(mess);
        _fillMonthly(mess);
        _fillKinds(mess);
        _loading = false;
      });
      _scrollToSection();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = apiErrorText(error, _l);
        _loading = false;
      });
    }
  }

  /// Reloads the mess after a save and refills only the section that was saved, so the
  /// unsaved edits of the other sections stay.
  Future<void> _refresh(String section) async {
    final mess = await const MessDetails().getMessDetails();
    if (!mounted) return;
    setState(() {
      _mess = mess;
      switch (section) {
        case 'basic':
          _fillBasic(mess);
        case 'timings':
          _fillTimings(mess);
        case 'offDays':
          _fillOffDays(mess);
        case 'monthly':
          _fillMonthly(mess);
        case 'serviceTypes':
          _fillKinds(mess);
      }
    });
    ref.invalidate(messDetailsFutureProvider); // the dashboard shows the new data
  }

  void _fillKinds(OwnerMessOut mess) {
    _kinds
      ..clear()
      ..addAll(mess.serviceTypes.map((e) => e.id).where((id) => id == 0 || id == 1));
  }

  Set<int> _storedKinds(OwnerMessOut mess) =>
      mess.serviceTypes.map((e) => e.id).where((id) => id == 0 || id == 1).toSet();

  Future<void> _saveKinds() {
    final mess = _mess!;
    return _save(
      'serviceTypes',
      validate: () => _kinds.isEmpty ? _l.text('editMess.serviceTypes.lastHint') : null,
      send: () async {
        final stored = _storedKinds(mess);
        if (stored.length == _kinds.length && stored.containsAll(_kinds)) {
          return false;
        }
        await const EditMessApiService().saveServiceTypes(_kinds.toList()..sort());
        return true;
      },
    );
  }

  Widget _buildServiceTypes(AppLocalizations l) {
    Widget kind(int id, String label) {
      final on = _kinds.contains(id);
      final isLast = on && _kinds.length == 1;
      return FilterChip(
        label: Text(label),
        selected: on,
        // The last switched-on kind cannot be turned off.
        onSelected: isLast
            ? null
            : (value) => setState(() {
                value ? _kinds.add(id) : _kinds.remove(id);
                _sections['serviceTypes']!
                  ..error = null
                  ..ok = null;
              }),
      );
    }

    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('editMess.serviceTypes.note'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              kind(0, l.text('editMess.serviceTypes.veg')),
              kind(1, l.text('editMess.serviceTypes.nonVeg')),
            ],
          ),
          if (_kinds.length == 1) ...[
            const SizedBox(height: 8),
            Text(
              l.text('editMess.serviceTypes.lastHint'),
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          _footer('serviceTypes', l, _saveKinds),
        ],
      ),
    );
  }

  void _fillBasic(OwnerMessOut mess) {
    _nameController.text = mess.name;
    _phoneController.text = mess.phone ?? '';
    _addressController.text = mess.address;
    _cityController.text = mess.city;
    _pincodeController.text = mess.pincode.toString();
    _descriptionController.text = mess.description;
  }

  TimeOfDay? _parseTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  void _fillTimings(OwnerMessOut mess) {
    for (final meal in mess.foodTypes) {
      final timing = _timings.putIfAbsent(meal.id, MealTiming.new);
      timing.start = null;
      timing.end = null;
    }
    for (final item in mess.timings) {
      final id = item.foodTypeId;
      final timing = id == null ? null : _timings[id];
      if (timing != null) {
        timing.start = _parseTime(item.startTime);
        timing.end = _parseTime(item.endTime);
      }
    }
  }

  void _fillOffDays(OwnerMessOut mess) {
    for (final meal in mess.foodTypes) {
      _timings.putIfAbsent(meal.id, MealTiming.new).offDays.clear();
    }
    for (final item in mess.offDays) {
      _timings[item.foodTypeId]?.offDays.add(item.offDay);
    }
  }

  void _fillMonthly(OwnerMessOut mess) {
    _monthly.clear();
    for (final meal in mess.foodTypes) {
      _monthly[meal.id] = MealPackageConfig()..monthly = true;
    }
    for (final item in mess.monthlyConfigs) {
      final config = _monthly[item.foodTypeId];
      if (config != null) {
        config
          ..monthlyCoins = item.monthlyCoins
          ..carryForward = item.isCarryForward
          ..carryForwardPoints = item.carryForwardPoints
          ..extendable = item.isExtendable
          ..extendedDays = item.extendedDays;
      }
    }
    _combos
      ..clear()
      ..addAll(mess.comboConfigs.map(ComboConfigInput.fromPackage));
    _monthlyVersion++;
  }

  /// Scrolls to the section the screen was opened for (default: stays at the top).
  void _scrollToSection() {
    final key = switch (widget.section) {
      EditSection.basic => null,
      EditSection.timings => _timingsKey,
      EditSection.offDays => _offDaysKey,
      EditSection.packages => _packagesKey,
    };
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(target);
      }
    });
  }

  // ----------------------------------------------------------------- saving

  /// Runs one section's save: validates first, then calls the server, shows the server
  /// error as it is, and on success confirms and refreshes from `GET /messes/me`.
  Future<void> _save(
    String key, {
    required String? Function() validate,
    required Future<bool> Function() send,
  }) async {
    final section = _sections[key]!;
    if (section.saving) return;
    final problem = validate();
    if (problem != null) {
      setState(() {
        section.error = problem;
        section.ok = null;
      });
      return;
    }
    setState(() {
      section.saving = true;
      section.error = null;
      section.ok = null;
    });
    try {
      final changed = await send();
      if (!mounted) return;
      if (!changed) {
        setState(() {
          section.saving = false;
          section.ok = _l.text('editMess.noChanges');
        });
        return;
      }
      await _refresh(key);
      if (!mounted) return;
      setState(() {
        section.saving = false;
        section.ok = _l.text('editMess.saved');
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        section.saving = false;
        section.error = apiErrorText(error, _l);
      });
    }
  }

  Future<void> _saveBasic() {
    final mess = _mess!;
    return _save(
      'basic',
      validate: () =>
          (_basicFormKey.currentState?.validate() ?? false) ? null : '',
      send: () async {
        // Only the fields that changed are sent, never a null.
        final body = <String, dynamic>{};
        void changed(String key, String value, String old) {
          if (value != old) body[key] = value;
        }

        changed('name', _nameController.text.trim(), mess.name);
        changed('address', _addressController.text.trim(), mess.address);
        changed(
          'description',
          _descriptionController.text.trim(),
          mess.description,
        );
        changed('phone', _phoneController.text.trim(), mess.phone ?? '');
        changed('city', _cityController.text.trim(), mess.city);
        changed(
          'pincode',
          _pincodeController.text.trim(),
          mess.pincode.toString(),
        );
        if (body.isEmpty) return false;
        await const EditMessApiService().saveBasic(body);
        return true;
      },
    ).then((_) {
      // An empty validation message only marks the field errors of the form.
      final section = _sections['basic']!;
      if (section.error == '' && mounted) {
        setState(() => section.error = null);
      }
    });
  }

  String? _validateTimings() {
    for (final meal in _mess!.foodTypes) {
      final timing = _timings[meal.id];
      if (timing == null || timing.start == null || timing.end == null) {
        return _l.text('addMess.validation.timingRequired');
      }
      if (timing.start == timing.end) {
        return _l.text('addMess.validation.timingInvalid');
      }
      // A meal ends on the day it starts: it cannot run past midnight.
      if (endsBeforeStart(timing.start!, timing.end!)) {
        return _l.text('addMess.validation.timingPastMidnight');
      }
    }
    return null;
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveTimings() {
    return _save(
      'timings',
      validate: _validateTimings,
      send: () async {
        final body = [
          for (final meal in _mess!.foodTypes)
            AddMessTimingRequest(
              foodServiceId: meal.id,
              startTime: _formatTime(_timings[meal.id]!.start!),
              endTime: _formatTime(_timings[meal.id]!.end!),
            ).toJson(),
        ];
        await const EditMessApiService().saveTimings(body);
        return true;
      },
    );
  }

  Future<void> _saveOffDays() {
    return _save(
      'offDays',
      validate: () {
        for (final meal in _mess!.foodTypes) {
          if ((_timings[meal.id]?.offDays.length ?? 0) > 6) {
            return _l.text('addMess.validation.offDaysInvalid');
          }
        }
        return null;
      },
      send: () async {
        final body = [
          for (final meal in _mess!.foodTypes)
            for (final day in (_timings[meal.id]?.offDays ?? <String>{}))
              AddMessOffDayRequest(foodServiceId: meal.id, offDay: day).toJson(),
        ];
        await const EditMessApiService().saveOffDays(body);
        return true;
      },
    );
  }

  String? _validateMonthly() {
    for (final meal in _mess!.foodTypes) {
      final config = _monthly[meal.id]!;
      if (config.monthlyCoins <= 0) {
        return _l.text('addMess.validation.monthlyCoinsRequired');
      }
      if (config.carryForward && config.carryForwardPoints <= 0) {
        return _l.text('addMess.validation.carryForwardRequired');
      }
      if (config.carryForward && config.carryForwardPoints > config.monthlyCoins) {
        return _l.text('addMess.validation.carryForwardTooHigh');
      }
      if (config.extendable && config.extendedDays <= 0) {
        return _l.text('addMess.validation.extendedDaysRequired');
      }
    }
    for (final combo in _combos) {
      final key = comboProblemKey(combo);
      if (key != null) return _l.text(key);
    }
    return null;
  }

  Future<void> _saveMonthly(int packageTypeId) {
    return _save(
      'monthly',
      validate: _validateMonthly,
      send: () async {
        final body = [
          for (final meal in _mess!.foodTypes)
            MonthlyPackageConfigRequest(
              packageTypeId: packageTypeId,
              foodServiceId: meal.id,
              monthlyCoins: _monthly[meal.id]!.monthlyCoins,
              isCarryForward: _monthly[meal.id]!.carryForward,
              carryForwardLimit: _monthly[meal.id]!.carryForwardPoints,
              isExtendable: _monthly[meal.id]!.extendable,
              extendedDays: _monthly[meal.id]!.extendedDays,
            ).toJson(),
        ];
        // The FULL combo list goes with the packages, so no combo is lost or doubled.
        await const EditMessApiService().saveMonthlyConfigs(
          body,
          comboConfigs: [
            for (final combo in _combos) combo.toJson(packageTypeId),
          ],
        );
        return true;
      },
    );
  }

  Future<void> _pickTime(int mealId, {required bool isStart}) async {
    final timing = _timings.putIfAbsent(mealId, MealTiming.new);
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (isStart ? timing.start : timing.end) ??
          const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    setState(() => isStart ? timing.start = picked : timing.end = picked);
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final localizations = _l;
    final mastersAsync = ref.watch(mastersProvider);
    final masters = mastersAsync.valueOrNull;
    final mess = _mess;

    Widget body;
    if (mastersAsync.hasError && masters == null) {
      body = MastersErrorView(error: mastersAsync.error!);
    } else if (_loading || masters == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_loadError != null || mess == null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError ?? '', textAlign: TextAlign.center),
            TextButton(
              onPressed: _load,
              child: Text(localizations.text('common.retry')),
            ),
          ],
        ),
      );
    } else {
      body = _buildContent(context, localizations, masters, mess);
    }

    return AppScaffold(
      showSignOut: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    localizations.text('editMess.title'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            body,
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l,
    Masters masters,
    OwnerMessOut mess,
  ) {
    final monthlyId = masters.monthlyPackageId;
    final flexibleId = masters.flexiblePackageId;
    final offeredPackageIds = mess.packageTypes.map((p) => p.id).toSet();
    final monthlyOffered = monthlyId != null && offeredPackageIds.contains(monthlyId);
    final meals = [...mess.foodTypes]..sort((a, b) => a.id.compareTo(b.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(context, l.text('addMess.basic.title')),
        _buildBasic(l),
        const SizedBox(height: 22),
        _title(context, l.text('editMess.serviceTypes.title')),
        _buildServiceTypes(l),
        const SizedBox(height: 22),
        _title(context, l.text('addMess.timings.title'), key: _timingsKey),
        for (final meal in meals) ...[
          _buildTimingCard(l, meal),
          const SizedBox(height: 10),
        ],
        _footer('timings', l, _saveTimings),
        const SizedBox(height: 22),
        _title(context, l.text('addMess.timings.closedDaysTitle'), key: _offDaysKey),
        for (final meal in meals) ...[
          _buildOffDaysCard(l, meal),
          const SizedBox(height: 10),
        ],
        _footer('offDays', l, _saveOffDays),
        if (monthlyOffered) ...[
          const SizedBox(height: 22),
          _title(context, l.text('editMess.monthly'), key: _packagesKey),
          for (final meal in meals) ...[
            PackageCard(
              key: ValueKey('monthly-${meal.id}-$_monthlyVersion'),
              mealLabel: meal.name,
              config: _monthly[meal.id]!,
              monthlyLocked: true,
              flexibleLocked: false,
              monthlyLabel: l.text('addMess.packages.monthlyPackage'),
              flexibleLabel: l.text('addMess.packages.flexiblePackage'),
              monthlyCoinsLabel: l.text('addMess.packages.monthlyCoins'),
              carryForwardLabel: l.text('addMess.packages.carryForward'),
              carryForwardLimitLabel: l.text(
                'addMess.packages.carryForwardLimit',
              ),
              extendableLabel: l.text('addMess.packages.extendable'),
              extendedDaysLabel: l.text('addMess.packages.extendedDays'),
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: 10),
          ],
          ComboPackagesEditor(
            l: l,
            meals: [for (final meal in meals) MasterItem(id: meal.id, name: meal.name)],
            combos: _combos,
            note: l.text('combo.saveNote'),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 10),
          _footer('monthly', l, () => _saveMonthly(monthlyId)),
        ],
        if (mess.packageTypes.any(
          (p) => p.id != monthlyId && p.id != flexibleId,
        )) ...[
          const SizedBox(height: 12),
          Text(
            l.text('editMess.unavailable'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 22),
        _buildReadOnly(context, l, mess),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _title(BuildContext context, String text, {Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  /// Save button with this section's own error and confirmation text.
  Widget _footer(String key, AppLocalizations l, Future<void> Function() onSave) {
    final section = _sections[key]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.error != null && section.error!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            section.error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        if (section.ok != null) ...[
          const SizedBox(height: 4),
          Text(
            section.ok!,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 10),
        PrimaryButton(
          label: section.saving
              ? l.text('editMess.saving')
              : l.text('editMess.save'),
          icon: Icons.save_rounded,
          onPressed: section.saving ? null : onSave,
        ),
      ],
    );
  }

  Widget _buildBasic(AppLocalizations l) {
    String? required(String? value, String message) =>
        (value == null || value.trim().isEmpty) ? message : null;

    return Form(
      key: _basicFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _nameController,
            label: l.text('addMess.basic.messName'),
            textInputAction: TextInputAction.next,
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty) {
                return l.text('addMess.validation.messNameRequired');
              }
              if (name.length < 3) {
                return l.text('addMess.validation.messNameShort');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneController,
            label: l.text('addMess.basic.phone'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) {
                return l.text('addMess.validation.phoneRequired');
              }
              if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                return l.text('addMess.validation.phoneInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _addressController,
            label: l.text('addMess.basic.address'),
            textInputAction: TextInputAction.next,
            maxLines: 2,
            validator: (value) =>
                required(value, l.text('addMess.validation.addressRequired')),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _cityController,
            label: l.text('addMess.basic.city'),
            textInputAction: TextInputAction.next,
            validator: (value) {
              final city = value?.trim() ?? '';
              if (city.isEmpty) {
                return l.text('addMess.validation.cityRequired');
              }
              if (!RegExp(r'^[A-Za-z0-9 -]+$').hasMatch(city)) {
                return l.text('addMess.validation.cityInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _pincodeController,
            label: l.text('addMess.basic.pincode'),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (value) {
              final pincode = value?.trim() ?? '';
              if (pincode.isEmpty) {
                return l.text('addMess.validation.pincodeRequired');
              }
              if (!RegExp(r'^[1-9]\d{5}$').hasMatch(pincode)) {
                return l.text('addMess.validation.pincodeInvalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _descriptionController,
            label: l.text('addMess.basic.description'),
            maxLines: 3,
            validator: (value) => required(
              value,
              l.text('addMess.validation.descriptionRequired'),
            ),
          ),
          _footer('basic', l, _saveBasic),
        ],
      ),
    );
  }

  Widget _buildTimingCard(AppLocalizations l, OwnerMessNamedItem meal) {
    final timing = _timings.putIfAbsent(meal.id, MealTiming.new);
    String show(TimeOfDay? time) =>
        time == null ? l.text('addMess.timings.selectTime') : _formatTime(time);

    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TimeButton(
                  label: l.text('addMess.timings.startTime'),
                  value: show(timing.start),
                  onTap: () => _pickTime(meal.id, isStart: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TimeButton(
                  label: l.text('addMess.timings.endTime'),
                  value: show(timing.end),
                  onTap: () => _pickTime(meal.id, isStart: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOffDaysCard(AppLocalizations l, OwnerMessNamedItem meal) {
    final timing = _timings.putIfAbsent(meal.id, MealTiming.new);

    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ClosedDaysPicker(
            closedDays: timing.offDays,
            dayLabel: (day) => l.text('day.$day'),
            closedLabel: l.text('offDays.closed'),
            noneLabel: l.text('offDays.none'),
            onToggle: (day) => setState(() {
              if (!timing.offDays.remove(day)) timing.offDays.add(day);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnly(
    BuildContext context,
    AppLocalizations l,
    OwnerMessOut mess,
  ) {
    String names(List<OwnerMessNamedItem> items) =>
        items.map((e) => e.name).join(', ');

    Widget row(String label, List<OwnerMessNamedItem> items) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: items.isEmpty ? '-' : names(items)),
          ],
        ),
      ),
    );

    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('editMess.fixedTitle'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l.text('editMess.fixedNote'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          row(l.text('addMess.options.meals'), mess.foodTypes),
          row(l.text('addMess.options.foodType'), mess.serviceTypes),
          row(l.text('addMess.options.serviceType'), mess.servicesOffered),
          row(l.text('addMess.packages.title'), mess.packageTypes),
        ],
      ),
    );
  }
}
