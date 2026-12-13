import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/combo/presentation/combo_request_section.dart';
import 'package:mess_demo_apk1/features/customer_search/data/flexible_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/messOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/monthly_package.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/blocked_meals.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';

/// Request details page: pick the meals, the package, the service and Veg/Non-Veg.
/// Every selected meal becomes its own request; service and Veg/Non-Veg are mess-wide
/// choices shared by all of them.
class MessDetailScreen extends ConsumerStatefulWidget {
  const MessDetailScreen({super.key, required this.mess});
  final MessOut mess;

  @override
  ConsumerState<MessDetailScreen> createState() => _MessDetailScreenState();
}

class _MessDetailScreenState extends ConsumerState<MessDetailScreen> {
  // Server errors are shown in the user's language (apiErrorText).
  AppLocalizations get _l => AppLocalizations(ref.read(selectedLanguageProvider));

  int? _selectedPackageTypeId; // an id from mess.packageTypes
  Masters? _masters; // package ids of Monthly / Flexible come from GET /masters
  final Set<int> _selectedVegNonVegTypeIds = {};
  int? _selectedServiceOfferedId; // single choice, from the services this mess offers
  final Set<int> _selectedFoodTypeIds = {};
  final _daysController = TextEditingController();
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    if (widget.mess.foodVegNonVegTypes.isNotEmpty) {
      _selectedVegNonVegTypeIds.add(
        widget.mess.foodVegNonVegTypes.first.typeId,
      );
    }
    if (widget.mess.foodServiceTypes.isNotEmpty) {
      _selectedServiceOfferedId =
          widget.mess.foodServiceTypes.first.foodServiceTypeId;
    }
    if (widget.mess.packageTypes.length == 1) {
      _selectedPackageTypeId = widget.mess.packageTypes.first.packageTypeId;
    }
    // Load the customer's memberships and pending requests again so the meals they
    // already have are blocked from fresh data (the meals show normally meanwhile).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(customerHomeProvider);
    });
  }

  /// Meals the customer already has (active or pending) at any mess. Empty while the data
  /// loads or when it failed: nothing is blocked then and the server is the final check.
  Map<int, BlockedMeal> get _blocked {
    final data = ref.read(customerHomeProvider).valueOrNull;
    return data == null ? const {} : blockedMealsOf(data);
  }

  /// The selected meals without the blocked ones.
  Set<int> get _chosenMeals {
    final blocked = _blocked;
    return _selectedFoodTypeIds.where((id) => !blocked.containsKey(id)).toSet();
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  /// The customer-only Both choice: only when the mess offers BOTH Veg and Non-Veg and
  /// the masters list has an item with the code `both` (found by code).
  MasterItem? get _bothChoice {
    final masters = _masters;
    if (masters == null) return null;
    final offered = widget.mess.foodVegNonVegTypes.map((t) => t.typeId).toSet();
    final vegId = masters.vegServiceTypeId;
    final nonVegId = masters.nonVegServiceTypeId;
    if (vegId == null || nonVegId == null) return null;
    if (!offered.contains(vegId) || !offered.contains(nonVegId)) return null;
    return masters.bothServiceType;
  }

  bool _isPackage(int? masterId) =>
      masterId != null && _selectedPackageTypeId == masterId;

  bool get _isMonthly => _isPackage(_masters?.monthlyPackageId);
  bool get _isFlexible => _isPackage(_masters?.flexiblePackageId);

  List<MonthlyPackage> get _monthlyConfigs =>
      widget.mess.monthlyPackagesConfig ?? [];

  List<FlexiblePackageConfigOut> get _flexibleConfigs =>
      widget.mess.flexiblePackagesConfig ?? [];

  /// Whether the mess has a config for this meal under the chosen package.
  /// Before a package is chosen every meal can be tapped.
  bool _mealAvailable(int foodTypeId) {
    if (_isMonthly) {
      return _monthlyConfigs.any((c) => c.foodTypeId == foodTypeId);
    }
    if (_isFlexible) {
      return _flexibleConfigs.any((c) => c.foodTypeId == foodTypeId);
    }
    return true;
  }

  int get _monthlyTotalCoins {
    int total = 0;
    for (final id in _chosenMeals) {
      final cfg = _monthlyConfigs.where((c) => c.foodTypeId == id);
      if (cfg.isNotEmpty) total += cfg.first.monthlyCoins;
    }
    return total;
  }

  String _packageName(int? packageTypeId) {
    for (final pkg in widget.mess.packageTypes) {
      if (pkg.packageTypeId == packageTypeId) return pkg.packageName;
    }
    return '';
  }

  void _selectPackage(int packageTypeId) {
    setState(() {
      _selectedPackageTypeId = packageTypeId;
      _daysController.clear();
      // A meal the mess has no package for is not available any more.
      _selectedFoodTypeIds.removeWhere((id) => !_mealAvailable(id));
      _submitError = null;
    });
  }

  void _toggleMeal(int foodTypeId) {
    setState(() {
      if (!_selectedFoodTypeIds.remove(foodTypeId)) {
        _selectedFoodTypeIds.add(foodTypeId);
      }
      _submitError = null;
    });
  }

  void _selectVegNonVegType(int typeId) {
    setState(() {
      // Single choice: selecting one deselects the other.
      _selectedVegNonVegTypeIds
        ..clear()
        ..add(typeId);
      _submitError = null;
    });
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);

    if (_chosenMeals.isEmpty) {
      setState(() => _submitError = 'Select at least one meal.');
      return;
    }
    if (_selectedPackageTypeId == null) {
      setState(() => _submitError = 'Select a package type.');
      return;
    }
    if (_selectedVegNonVegTypeIds.isEmpty) {
      setState(() => _submitError = 'Select Veg or Non-Veg.');
      return;
    }

    final serviceTypeId = _selectedVegNonVegTypeIds.first; // veg / non-veg id
    final serviceOfferedId = _selectedServiceOfferedId;
    if (serviceOfferedId == null) {
      setState(() => _submitError = 'This mess has no service to choose from.');
      return;
    }
    if (!_isMonthly && !_isFlexible) {
      setState(() => _submitError = 'This package type is not supported.');
      return;
    }
    final packageTypeId = _selectedPackageTypeId!;
    final foodTypeIds = _chosenMeals.toList()..sort();

    int? days;
    if (!_isMonthly) {
      final text = _daysController.text.trim();
      days = RegExp(r'^[0-9]+$').hasMatch(text) ? int.tryParse(text) : null;

      if (days == null || days < 1 || days > 15) {
        setState(() => _submitError = 'Days must be between 1 and 15.');
        return;
      }
    }

    setState(() => _submitting = true);

    // One request per meal (food type), sent one after the other. A failure of one meal
    // does not stop the others; every meal reports its own result.
    final sent = <int>[];
    final sentIds = <int, String>{}; // meal -> request id (for Cancel in the result)
    final failed = <int, String>{};
    var profileMissing = false;
    for (final foodTypeId in foodTypeIds) {
      try {
        final PackageRequestResponse created;
        if (_isMonthly) {
          created = await const MonthlyPackageRequestApiService().createRequest(
            widget.mess.messId,
            MonthlyPackageRequest(
              foodTypeId: foodTypeId,
              serviceTypeId: serviceTypeId,
              serviceOfferedId: serviceOfferedId,
              packageTypeId: packageTypeId,
            ),
          );
        } else {
          created = await const FlexiblePackageRequestApiService().createRequest(
            widget.mess.messId,
            FlexiblePackageRequest(
              foodTypeId: foodTypeId,
              serviceTypeId: serviceTypeId,
              serviceOfferedId: serviceOfferedId,
              packageTypeId: packageTypeId,
              noOfDaysRequested: days!,
            ),
          );
        }
        sent.add(foodTypeId);
        sentIds[foodTypeId] = created.requestId;
      } on SessionExpiredException {
        // The session ended: the app goes back to sign-in, nothing more to send.
        if (mounted) setState(() => _submitting = false);
        return;
      } on ApiException catch (e) {
        if (e.statusCode == 403 &&
            e.message.toLowerCase().contains('complete your profile')) {
          // Every other meal would be refused the same way: stop and offer the profile.
          profileMissing = true;
          break;
        }
        failed[foodTypeId] = apiErrorText(e, _l);
      } catch (e) {
        failed[foodTypeId] = apiErrorText(e, _l);
      }
    }

    if (profileMissing) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _selectedFoodTypeIds.removeAll(sent);
      });
      _showProfileRequired(sent: sent, failed: failed);
      return;
    }

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _selectedFoodTypeIds.removeAll(sent); // a retry only sends the failed meals
    });
    _showResult(sent: sent, sentIds: sentIds, failed: failed);
  }

  /// 403 'Complete your profile first': offer the profile form; after saving it the user
  /// is back on this page with the same selection and sends the request again.
  void _showProfileRequired({
    required List<int> sent,
    required Map<int, String> failed,
  }) {
    final lines = <String>[
      for (final id in sent) '${_mealName(id)}: request sent',
      for (final entry in failed.entries)
        '${_mealName(entry.key)}: ${entry.value}',
      'Complete your profile first.',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Profile needed'),
        content: Text(lines.join('\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(
                context,
              ).pushNamed(RouteConstants.customerForm, arguments: true);
            },
            child: const Text('Complete profile'),
          ),
        ],
      ),
    );
  }

  String _mealName(int foodTypeId) {
    for (final food in widget.mess.foodServices) {
      if (food.foodTypeId == foodTypeId) return food.foodTypeName;
    }
    return 'Meal $foodTypeId';
  }

  void _showResult({
    required List<int> sent,
    required Map<int, String> sentIds,
    required Map<int, String> failed,
  }) {
    final allSent = failed.isEmpty;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _ResultDialog(
        title: allSent
            ? 'Request submitted'
            : sent.isEmpty
            ? 'Request failed'
            : 'Some requests failed',
        sent: [
          for (final id in sent) (_mealName(id), sentIds[id]!),
        ],
        failed: [
          for (final entry in failed.entries)
            (_mealName(entry.key), entry.value),
        ],
        monthly: _isMonthly,
        onOk: () {
          Navigator.of(dialogContext).pop();
          // Some request may have been sent even when not all were: the home
          // (kept below in the stack) must load again to show the new pending card.
          ref.invalidate(customerHomeProvider);
          if (allSent) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              RouteConstants.customerDashboard,
              (route) => false,
            );
          }
        },
      ),
    );
  }

  String _summaryText() {
    final meals = _chosenMeals.toList()..sort();
    final parts = <String>[
      meals.isEmpty ? 'no meal selected' : meals.map(_mealName).join(', '),
      if (_selectedPackageTypeId != null) _packageName(_selectedPackageTypeId),
    ];
    for (final service in widget.mess.foodServiceTypes) {
      if (service.foodServiceTypeId == _selectedServiceOfferedId) {
        parts.add(service.foodServiceTypeName);
      }
    }
    for (final type in widget.mess.foodVegNonVegTypes) {
      if (_selectedVegNonVegTypeIds.contains(type.typeId)) {
        parts.add(type.typeName);
      }
    }
    final both = _bothChoice;
    if (both != null && _selectedVegNonVegTypeIds.contains(both.id)) {
      parts.add(both.name);
    }
    return 'You are requesting: ${parts.join(' · ')}';
  }

  Widget _sectionTitle(TextTheme textTheme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildMeals(TextTheme textTheme) {
    final foods = widget.mess.foodServices;
    final pkgName = _packageName(_selectedPackageTypeId);
    final blocked = _blocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(textTheme, 'Which meal do you want?'),
        if (foods.isEmpty)
          const Text('This mess has not listed any meals.')
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: foods.map((food) {
              final available = _mealAvailable(food.foodTypeId);
              final block = blocked[food.foodTypeId];
              final selected =
                  block == null &&
                  _selectedFoodTypeIds.contains(food.foodTypeId);

              var label = food.foodTypeName;
              if (!available) {
                label = '$label (Not available for $pkgName)';
              } else if (_isMonthly) {
                final cfg = _monthlyConfigs.firstWhere(
                  (c) => c.foodTypeId == food.foodTypeId,
                );
                label = '$label (${cfg.monthlyCoins} coins)';
              }

              // A meal the customer already has (active or pending, at any mess) is greyed
              // out with a short reason under its name.
              String? reason;
              if (block != null) {
                reason = block.isActive ? 'Already active' : 'Request pending';
                final name = block.messName?.trim() ?? '';
                if (name.isNotEmpty && name.length <= 18) {
                  reason = '$reason at $name';
                }
              }

              return FilterChip(
                label: reason == null
                    ? Text(label)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label),
                          Text(
                            reason,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                selected: selected,
                onSelected: available && block == null
                    ? (_) => _toggleMeal(food.foodTypeId)
                    : null,
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildPackages(TextTheme textTheme) {
    final packages = widget.mess.packageTypes;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(textTheme, 'Package type'),
        Wrap(
          spacing: 10,
          children: packages.map((pkg) {
            return ChoiceChip(
              label: Text(pkg.packageName),
              selected: _selectedPackageTypeId == pkg.packageTypeId,
              onSelected: (_) => _selectPackage(pkg.packageTypeId),
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        for (final pkg in packages)
          if (pkg.packageTypeId == _masters?.monthlyPackageId)
            Text('${pkg.packageName}: fixed coins for the month.', style: muted)
          else if (pkg.packageTypeId == _masters?.flexiblePackageId)
            Text('${pkg.packageName}: choose how many days.', style: muted),
        if (_isFlexible) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 2,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Days per meal (1-15)',
              counterText: '',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(TextTheme textTheme) {
    final lines = <String>[_summaryText()];
    if (_isMonthly) {
      lines.add('Total: $_monthlyTotalCoins coins');
    } else if (_isFlexible) {
      final days = int.tryParse(_daysController.text.trim());
      if (days != null && days >= 1 && days <= 15) {
        lines.add('$days days, $days coins per meal');
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lines.first, style: textTheme.bodyMedium),
          for (final extra in lines.skip(1)) ...[
            const SizedBox(height: 4),
            Text(
              extra,
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mess = widget.mess;
    final textTheme = Theme.of(context).textTheme;

    final mastersAsync = ref.watch(mastersProvider);
    final masters = mastersAsync.valueOrNull;
    ref.watch(customerHomeProvider); // blocked meals follow this data
    if (masters == null) {
      return Scaffold(
        appBar: AppBar(title: Text(mess.messName)),
        body: mastersAsync.hasError
            ? MastersErrorView(error: mastersAsync.error!)
            : const Center(child: CircularProgressIndicator()),
      );
    }
    _masters = masters;

    return Scaffold(
      appBar: AppBar(title: Text(mess.messName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mess.messName,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(mess.messAddress, style: textTheme.bodyMedium),
            Text(
              '${mess.messCity} - ${mess.messPincode}',
              style: textTheme.bodySmall,
            ),
            if (mess.messPhone != null) ...[
              const SizedBox(height: 4),
              Text(mess.messPhone!, style: textTheme.bodySmall),
            ],
            const SizedBox(height: 20),

            if (mess.packageTypes.isEmpty)
              const Text('No packages available for this mess.')
            else ...[
              _buildMeals(textTheme),
              const SizedBox(height: 20),
              _buildPackages(textTheme),
              if (mess.foodServiceTypes.isNotEmpty) ...[
                const SizedBox(height: 20),
                _sectionTitle(textTheme, 'Service'),
                Wrap(
                  spacing: 10,
                  children: mess.foodServiceTypes.map((service) {
                    return ChoiceChip(
                      label: Text(service.foodServiceTypeName),
                      selected:
                          _selectedServiceOfferedId ==
                          service.foodServiceTypeId,
                      onSelected: (_) => setState(() {
                        _selectedServiceOfferedId = service.foodServiceTypeId;
                        _submitError = null;
                      }),
                    );
                  }).toList(),
                ),
              ],
              if (mess.foodVegNonVegTypes.isNotEmpty) ...[
                const SizedBox(height: 20),
                _sectionTitle(textTheme, 'Veg / Non-Veg'),
                Wrap(
                  spacing: 10,
                  children: [
                    for (final type in mess.foodVegNonVegTypes)
                      ChoiceChip(
                        label: Text(type.typeName),
                        selected: _selectedVegNonVegTypeIds.contains(
                          type.typeId,
                        ),
                        onSelected: (_) => _selectVegNonVegType(type.typeId),
                      ),
                    if (_bothChoice != null)
                      ChoiceChip(
                        label: Text(_bothChoice!.name),
                        selected: _selectedVegNonVegTypeIds.contains(
                          _bothChoice!.id,
                        ),
                        onSelected: (_) =>
                            _selectVegNonVegType(_bothChoice!.id),
                      ),
                  ],
                ),
              ],
              ComboRequestSection(
                mess: mess,
                monthlyPackageTypeId: _masters?.monthlyPackageId,
                serviceTypeId: _selectedVegNonVegTypeIds.isEmpty
                    ? null
                    : _selectedVegNonVegTypeIds.first,
                serviceOfferedId: _selectedServiceOfferedId,
              ),
              const SizedBox(height: 20),
              _buildSummary(textTheme),

              if (_submitError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _submitError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Request'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The result of sending: one line per meal (sent or not sent with the server's message)
/// and, for every request that was sent, a Cancel button so the customer can change
/// their mind right away.
class _ResultDialog extends ConsumerStatefulWidget {
  const _ResultDialog({
    required this.title,
    required this.sent,
    required this.failed,
    required this.monthly,
    required this.onOk,
  });

  final String title;

  /// (meal name, request id)
  final List<(String, String)> sent;

  /// (meal name, server message)
  final List<(String, String)> failed;
  final bool monthly;
  final VoidCallback onOk;

  @override
  ConsumerState<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends ConsumerState<_ResultDialog> {
  // Server errors are shown in the user's language (apiErrorText).
  AppLocalizations get _l => AppLocalizations(ref.read(selectedLanguageProvider));

  final Set<String> _cancelled = {};
  final Set<String> _busy = {};
  final Map<String, String> _errors = {};

  Future<void> _cancel(String requestId) async {
    if (_busy.contains(requestId)) return;
    setState(() => _busy.add(requestId)); // also blocks a second tap during the confirm
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (confirmContext) => AlertDialog(
        title: const Text('Cancel this request?'),
        content: const Text(
          'The owner will not see it any more. You can send a new request later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(confirmContext).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(confirmContext).pop(true),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _busy.remove(requestId));
      return;
    }
    try {
      if (widget.monthly) {
        await const MonthlyPackageRequestApiService().cancelRequest(requestId);
      } else {
        await const FlexiblePackageRequestApiService().cancelRequest(requestId);
      }
      _cancelled.add(requestId);
      _errors.remove(requestId);
    } catch (e) {
      _errors[requestId] = apiErrorText(e, _l);
    }
    ref.invalidate(customerHomeProvider);
    if (!mounted) return;
    setState(() => _busy.remove(requestId));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (meal, requestId) in widget.sent) ...[
              // One row per meal: the text on the left, its own small Cancel on the right.
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _cancelled.contains(requestId)
                          ? '$meal request cancelled'
                          : '$meal request sent',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (!_cancelled.contains(requestId))
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: _busy.contains(requestId)
                          ? null
                          : () => _cancel(requestId),
                      child: const Text('Cancel'),
                    ),
                ],
              ),
              if (_errors[requestId] != null)
                Text(
                  _errors[requestId]!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 4),
            ],
            for (final (meal, message) in widget.failed) ...[
              Text('$meal was not sent: $message'),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      actions: [TextButton(onPressed: widget.onOk, child: const Text('OK'))],
    );
  }
}
