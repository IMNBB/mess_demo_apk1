import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/blocked_meals.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';
import 'package:mess_demo_apk1/features/customer_search/data/messOut.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

/// The combo packages of a mess on the customer's mess details page: the meals as
/// "Lunch + Dinner", coins, days, extra days and carry-forward, and one Request button
/// per combo. A combo is requested by its package id (`monthly_config_id`), as ONE request.
/// The service and Veg / Non-Veg choices are the ones of the page above ([serviceTypeId],
/// [serviceOfferedId]). A combo is greyed out while the customer already has a live
/// request or wallet for any of its meals (the server is the final check).
class ComboRequestSection extends ConsumerStatefulWidget {
  const ComboRequestSection({
    super.key,
    required this.mess,
    required this.monthlyPackageTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
  });

  final MessOut mess;

  /// The Monthly package type id from GET /masters; null hides the section.
  final int? monthlyPackageTypeId;
  final int? serviceTypeId;
  final int? serviceOfferedId;

  @override
  ConsumerState<ComboRequestSection> createState() =>
      _ComboRequestSectionState();
}

class _ComboRequestSectionState extends ConsumerState<ComboRequestSection> {
  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  String? _busyId; // the combo being requested
  final Map<String, String> _errors = {}; // combo id -> the server's message

  String _mealName(int id) {
    for (final food in widget.mess.foodServices) {
      if (food.foodTypeId == id) return food.foodTypeName;
    }
    return '#$id';
  }

  String _mealsLabel(ComboPackage combo) {
    final ids = [...combo.mealIds]..sort();
    return comboMealsLabel(ids.map(_mealName));
  }

  Future<void> _request(ComboPackage combo) async {
    final l = _l;
    final packageTypeId = widget.monthlyPackageTypeId;
    final serviceTypeId = widget.serviceTypeId;
    final serviceOfferedId = widget.serviceOfferedId;
    final configId = combo.monthlyConfigId;
    if (_busyId != null ||
        configId == null ||
        packageTypeId == null ||
        serviceTypeId == null ||
        serviceOfferedId == null) {
      return;
    }
    final label = _mealsLabel(combo);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('combo.confirmTitle')),
        content: Text(
          l
              .text('combo.confirmBody')
              .replaceAll('{meals}', label)
              .replaceAll('{coins}', '${combo.monthlyCoins}')
              .replaceAll('{days}', '${combo.validityDays ?? 0}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('combo.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.text('combo.request')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busyId = configId;
      _errors.remove(configId);
    });
    try {
      final created = await const MonthlyPackageRequestApiService().createRequest(
        widget.mess.messId,
        MonthlyPackageRequest(
          serviceTypeId: serviceTypeId,
          serviceOfferedId: serviceOfferedId,
          packageTypeId: packageTypeId,
          monthlyConfigId: configId,
        ),
      );
      if (!mounted) return;
      setState(() => _busyId = null);
      ref.invalidate(customerHomeProvider);
      await _showSent(created, label);
    } on SessionExpiredException {
      // The session ended: the app goes back to sign-in.
      if (mounted) setState(() => _busyId = null);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busyId = null);
      if (e.statusCode == 403 &&
          e.message.toLowerCase().contains('complete your profile')) {
        _showProfileRequired();
        return;
      }
      // 400 / 404 / 409 and the rest: the server's own message.
      setState(() => _errors[configId] = apiErrorText(e, _l));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errors[configId] = apiErrorText(e, _l);
      });
    }
  }

  void _showProfileRequired() {
    final l = _l;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('combo.profileTitle')),
        content: Text(l.text('combo.profileBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.text('combo.cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(
                context,
              ).pushNamed(RouteConstants.customerForm, arguments: true);
            },
            child: Text(l.text('combo.completeProfile')),
          ),
        ],
      ),
    );
  }

  Future<void> _showSent(PackageRequestResponse created, String label) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _ComboSentDialog(
        requestId: created.requestId,
        meals: created.meals.label ?? label,
        onOk: () {
          Navigator.of(dialogContext).pop();
          // The home (kept below in the stack) loads again to show the new pending card.
          ref.invalidate(customerHomeProvider);
          Navigator.of(context).pushNamedAndRemoveUntil(
            RouteConstants.customerDashboard,
            (route) => false,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A combo can only be requested by its code, so one without it is not offered.
    final combos = widget.mess.comboPackagesConfig
        .where((combo) => combo.monthlyConfigId != null)
        .toList();
    if (combos.isEmpty || widget.monthlyPackageTypeId == null) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final home = ref.watch(customerHomeProvider).valueOrNull;
    final blocked = home == null ? const <int, BlockedMeal>{} : blockedMealsOf(home);
    final textTheme = Theme.of(context).textTheme;
    final canChoose = widget.serviceTypeId != null && widget.serviceOfferedId != null;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('combo.customerTitle'),
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l.text('combo.customerNote'),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          for (final combo in combos)
            _card(l, textTheme, combo, blocked, canChoose),
        ],
      ),
    );
  }

  Widget _card(
    AppLocalizations l,
    TextTheme textTheme,
    ComboPackage combo,
    Map<int, BlockedMeal> blocked,
    bool canChoose,
  ) {
    final blockedMeals = [
      for (final id in combo.mealIds)
        if (blocked.containsKey(id)) _mealName(id),
    ];
    final isBlocked = blockedMeals.isNotEmpty;
    final busy = _busyId == combo.monthlyConfigId;
    final error = _errors[combo.monthlyConfigId];
    final lines = <String>[
      l
          .text('combo.line')
          .replaceAll('{coins}', '${combo.monthlyCoins}')
          .replaceAll('{days}', '${combo.validityDays ?? 0}'),
      if (combo.isExtendable)
        l.text('combo.extraLine').replaceAll('{n}', '${combo.extendedDays}'),
      if (combo.isCarryForward)
        l
            .text('combo.carryLine')
            .replaceAll('{n}', '${combo.carryForwardPoints}'),
    ];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _mealsLabel(combo),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l.text('combo.badge'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final line in lines)
            Text(line, style: textTheme.bodyMedium),
          if (isBlocked) ...[
            const SizedBox(height: 6),
            Text(
              l
                  .text('combo.blocked')
                  .replaceAll('{meals}', comboMealsLabel(blockedMeals)),
              style: const TextStyle(color: AppColors.amber, fontSize: 12),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 6),
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: (isBlocked || busy || !canChoose || _busyId != null)
                  ? null
                  : () => _request(combo),
              child: busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.text('combo.request')),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Request submitted" after a combo request, with Cancel (the same cancel as the single
/// meal result dialog) and OK.
class _ComboSentDialog extends ConsumerStatefulWidget {
  const _ComboSentDialog({
    required this.requestId,
    required this.meals,
    required this.onOk,
  });

  final String requestId;
  final String meals;
  final VoidCallback onOk;

  @override
  ConsumerState<_ComboSentDialog> createState() => _ComboSentDialogState();
}

class _ComboSentDialogState extends ConsumerState<_ComboSentDialog> {
  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  bool _cancelled = false;
  bool _busy = false;
  String? _error;

  Future<void> _cancel() async {
    if (_busy) return;
    final l = _l;
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (confirmContext) => AlertDialog(
        title: Text(l.text('requests.cancelTitle')),
        content: Text(l.text('requests.cancelBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(confirmContext).pop(false),
            child: Text(l.text('requests.cancelKeep')),
          ),
          TextButton(
            onPressed: () => Navigator.of(confirmContext).pop(true),
            child: Text(l.text('requests.cancelConfirm')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _busy = false);
      return;
    }
    try {
      await const MonthlyPackageRequestApiService().cancelRequest(
        widget.requestId,
      );
      _cancelled = true;
      _error = null;
    } catch (e) {
      _error = apiErrorText(e, _l);
    }
    ref.invalidate(customerHomeProvider);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    return AlertDialog(
      title: Text(l.text('combo.sentTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (_cancelled ? l.text('combo.cancelledBody') : l.text('combo.sentBody'))
                .replaceAll('{meals}', widget.meals),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        if (!_cancelled)
          TextButton(
            onPressed: _busy ? null : _cancel,
            child: Text(l.text('combo.cancelRequest')),
          ),
        TextButton(onPressed: widget.onOk, child: Text(l.text('combo.ok'))),
      ],
    );
  }
}
