import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/customer_requests/provider/my_requests_provider.dart';

/// One status chip: the localization key and the `status` query value (null = All).
const _statusFilters = <(String, String?)>[
  ('requests.statusPending', 'pending'),
  ('requests.statusApproved', 'approved'),
  ('requests.statusRejected', 'rejected'),
  ('requests.statusExpired', 'expired'),
  ('requests.statusCancelled', 'cancelled'),
  ('requests.statusAll', null),
];

/// "My requests": a Monthly and a Flexible tab, each with status chips and Load more.
class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key, this.embedded = false});

  /// True when shown as the My mess tab of the customer shell (no back button, no own Scaffold).
  final bool embedded;

  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen> {
  RequestKind _kind = RequestKind.monthly;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    // Both kinds are watched so each tab keeps its chip and loaded pages while this
    // screen is open.
    final monthlyState = ref.watch(myRequestsProvider(RequestKind.monthly));
    final flexibleState = ref.watch(myRequestsProvider(RequestKind.flexible));
    final state = _kind == RequestKind.monthly ? monthlyState : flexibleState;
    final notifier = ref.read(myRequestsProvider(_kind).notifier);
    final masters = ref.watch(mastersProvider).valueOrNull;

    return AppScaffold(
      showBackButton: !widget.embedded,
      embedded: widget.embedded,
      onRefresh: notifier.reload,
      child: Padding(
        padding: EdgeInsets.only(top: widget.embedded ? 4 : 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.text('myRequests.title'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _KindTabs(
              kind: _kind,
              monthlyLabel: l.text('requests.kindMonthly'),
              flexibleLabel: l.text('requests.kindFlexible'),
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in _statusFilters) ...[
                    ChoiceChip(
                      label: Text(l.text(filter.$1)),
                      selected: state.status == filter.$2,
                      onSelected: (_) => notifier.selectStatus(filter.$2),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            _body(l, state, notifier, masters),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l,
    MyRequestsState state,
    MyRequestsNotifier notifier,
    Masters? masters,
  ) {
    if (state.loading && state.items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.error != null && state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 30),
        child: Column(
          children: [
            Text(apiErrorText(state.error!, l), textAlign: TextAlign.center),
            TextButton(
              onPressed: notifier.reload,
              child: Text(l.text('common.retry')),
            ),
          ],
        ),
      );
    }
    if (state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Center(
          child: Text(
            l.text('myRequests.empty'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }
    return Column(
      children: [
        if (state.loading) const LinearProgressIndicator(),
        for (final request in state.items)
          MyRequestCard(
            key: ValueKey('${request.kind.name}-${request.requestId}'),
            request: request,
            masters: masters,
            onChanged: () {
              notifier.reload();
              ref.invalidate(customerHomeProvider);
            },
          ),
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              apiErrorText(state.error!, l),
              textAlign: TextAlign.center,
            ),
          ),
        if (state.hasMore)
          state.loadingMore
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                )
              : TextButton(
                  onPressed: notifier.loadMore,
                  child: Text(l.text('myRequests.loadMore')),
                ),
      ],
    );
  }
}

/// The Monthly / Flexible switch (same look as the owner request screen).
class _KindTabs extends StatelessWidget {
  const _KindTabs({
    required this.kind,
    required this.monthlyLabel,
    required this.flexibleLabel,
    required this.onChanged,
  });

  final RequestKind kind;
  final String monthlyLabel;
  final String flexibleLabel;
  final ValueChanged<RequestKind> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: monthlyLabel,
              icon: Icons.calendar_month_rounded,
              selected: kind == RequestKind.monthly,
              onTap: () => onChanged(RequestKind.monthly),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _Tab(
              label: flexibleLabel,
              icon: Icons.event_repeat_rounded,
              selected: kind == RequestKind.flexible,
              onTap: () => onChanged(RequestKind.flexible),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.chip),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
