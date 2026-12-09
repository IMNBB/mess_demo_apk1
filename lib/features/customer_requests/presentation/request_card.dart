import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_shell/provider/customer_tab_provider.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_requests_api.dart';

/// Icon of a meal by its master name (breakfast, lunch, dinner); a plain fork and knife
/// for any other name.
IconData mealIconFor(String? mealName) {
  final name = (mealName ?? '').toLowerCase();
  if (name.contains('breakfast')) return Icons.free_breakfast_rounded;
  if (name.contains('lunch')) return Icons.lunch_dining_rounded;
  if (name.contains('dinner')) return Icons.dinner_dining_rounded;
  return Icons.restaurant_rounded;
}

/// "5h 20m left" (the unit letters and the wording come from the localization maps).
/// Computed from the clock now, so it moves forward on every refresh.
String timeLeftText(AppLocalizations l, DateTime expiresAt) {
  final seconds = expiresAt.difference(DateTime.now()).inSeconds;
  final minutes = seconds <= 0 ? 0 : (seconds + 59) ~/ 60;
  final hours = minutes ~/ 60;
  final h = l.text('requests.hourShort');
  final m = l.text('requests.minuteShort');
  final time = hours > 0 ? '$hours$h ${minutes % 60}$m' : '$minutes$m';
  return l.text('requests.expiresIn').replaceAll('{time}', time);
}

String requestStatusLabel(AppLocalizations l, String status) {
  return switch (status) {
    'pending' => l.text('requests.statusPending'),
    'approved' => l.text('requests.statusApproved'),
    'rejected' => l.text('requests.statusRejected'),
    'expired' => l.text('requests.statusExpired'),
    'cancelled' => l.text('requests.statusCancelled'),
    _ => status,
  };
}

/// A small coloured pill with [label].
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// One request of the customer, by status: pending (time left, Cancel when allowed),
/// rejected (the owner's reason, Send a new request), expired (nobody answered, Send a
/// new request), approved and cancelled (one line). [onChanged] runs after a cancel
/// attempt so the screen reloads its list.
class MyRequestCard extends ConsumerStatefulWidget {
  const MyRequestCard({
    super.key,
    required this.request,
    this.masters,
    this.onChanged,
  });

  final MyRequest request;
  final Masters? masters;
  final VoidCallback? onChanged;

  @override
  ConsumerState<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends ConsumerState<MyRequestCard> {
  bool _cancelling = false;

  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  Future<void> _cancel() async {
    // One dialog or one running cancel at a time (a second tap is ignored).
    if (_cancelling) return;
    setState(() => _cancelling = true);
    final l = _l;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('requests.cancelTitle')),
        content: Text(l.text('requests.cancelBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('requests.cancelKeep')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.text('requests.cancelConfirm')),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _cancelling = false);
      return;
    }

    String message;
    try {
      await const MyRequestsApiService().cancel(widget.request);
      message = l.text('requests.cancelled');
    } catch (error) {
      // 404 / 409 / 410: the server's own message. The list is reloaded either way
      // because the request may no longer be pending.
      message = apiErrorText(error, l);
    }
    if (!mounted) return;
    setState(() => _cancelling = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final request = widget.request;
    final masters = widget.masters;
    final textTheme = Theme.of(context).textTheme;

    final messName = (request.messName?.trim().isNotEmpty ?? false)
        ? request.messName!
        : l.text('requests.unknownMess');
    final mealName =
        request.mealLabel ?? masters?.foodTypeName(request.foodTypeId) ?? '';
    final kindLabel = request.kind == RequestKind.monthly
        ? l.text('requests.kindMonthly')
        : l.text('requests.kindFlexible');
    final details = <String>[
      kindLabel,
      if (request.meals.isCombo) l.text('combo.badge'),
      if (request.serviceOfferedName != null) request.serviceOfferedName!,
      if (request.serviceTypeName != null) request.serviceTypeName!,
    ].join(' · ');

    final (pillColor, pillBackground) = switch (request.status) {
      'pending' => (AppColors.amber, AppColors.amberSoft),
      'approved' => (AppColors.primary, AppColors.primarySoft),
      'rejected' => (AppColors.danger, AppColors.dangerSoft),
      _ => (AppColors.textMuted, AppColors.border),
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  messName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: requestStatusLabel(l, request.status),
                color: pillColor,
                background: pillBackground,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(mealIconFor(mealName), size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  mealName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(details, style: const TextStyle(color: AppColors.textMuted)),
          ..._statusPart(l, request),
        ],
      ),
    );
  }

  List<Widget> _statusPart(AppLocalizations l, MyRequest request) {
    const gap = SizedBox(height: 12);
    switch (request.status) {
      case 'pending':
        return [
          gap,
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 18,
                color: AppColors.amber,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  timeLeftText(l, request.expiresAt),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (request.canCancel) ...[
            gap,
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _cancelling ? null : _cancel,
                icon: _cancelling
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.close_rounded),
                label: Text(l.text('requests.cancel')),
              ),
            ),
          ],
        ];
      case 'rejected':
        final reason = request.rejectionReason?.trim();
        return [
          gap,
          Text(
            l.text('requests.reasonLabel'),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            (reason == null || reason.isEmpty)
                ? l.text('requests.noReason')
                : reason,
          ),
          gap,
          _sendNewButton(l),
        ];
      case 'expired':
        return [
          gap,
          Text(
            l.text(
              request.respondedAt != null
                  ? 'requests.packageEnded'
                  : 'requests.expiredText',
            ),
          ),
          gap,
          _sendNewButton(l),
        ];
      case 'approved':
        return [gap, Text(l.text('requests.approvedText'))];
      case 'cancelled':
        return [gap, Text(l.text('requests.cancelledText'))];
      default:
        return const [];
    }
  }

  Widget _sendNewButton(AppLocalizations l) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.icon(
        // Find a mess is the Search tab of the customer shell (never a second copy).
        onPressed: () => ref.read(customerTabProvider.notifier).state =
            CustomerTab.search,
        icon: const Icon(Icons.search_rounded),
        label: Text(l.text('requests.sendNew')),
      ),
    );
  }
}
