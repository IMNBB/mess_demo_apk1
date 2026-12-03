import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/constants/route_constants.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/my_wallet_card.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';

/// One status chip: the localization key and the `status` query value (null = All).
const _statusFilters = <(String, String?)>[
  ('home.statusActive', 'active'),
  ('home.statusBlocked', 'frozen'),
  ('requests.statusExpired', 'expired'),
  ('wallets.statusCarried', 'carried_forward'),
  ('requests.statusAll', null),
];

/// "My wallets": a Monthly and a Flexible tab, each with status chips and Load more.
/// Expired and carried-forward wallets stay here as history. Tapping a card opens the
/// wallet detail.
class MyWalletsScreen extends ConsumerStatefulWidget {
  const MyWalletsScreen({super.key, this.embedded = false});

  /// True when shown as the Wallets tab of the customer shell (no back button, no own Scaffold).
  final bool embedded;

  @override
  ConsumerState<MyWalletsScreen> createState() => _MyWalletsScreenState();
}

class _MyWalletsScreenState extends ConsumerState<MyWalletsScreen> {
  RequestKind _kind = RequestKind.monthly;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    // Both kinds are watched so each tab keeps its chip and loaded pages while this
    // screen is open.
    final monthlyState = ref.watch(myWalletsProvider(RequestKind.monthly));
    final flexibleState = ref.watch(myWalletsProvider(RequestKind.flexible));
    final state = _kind == RequestKind.monthly ? monthlyState : flexibleState;
    final notifier = ref.read(myWalletsProvider(_kind).notifier);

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
              l.text('wallets.myWallets'),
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
            _body(l, state, notifier),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l,
    MyWalletsState state,
    MyWalletsNotifier notifier,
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
        child: Center(
          child: Column(
            children: [
              Text(apiErrorText(state.error!, l), textAlign: TextAlign.center),
              TextButton(
                onPressed: notifier.reload,
                child: Text(l.text('common.retry')),
              ),
            ],
          ),
        ),
      );
    }
    if (state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Center(
          child: Text(
            l.text('wallets.empty'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }
    return Column(
      children: [
        if (state.loading) const LinearProgressIndicator(),
        for (final wallet in state.items)
          MyWalletCard(
            key: ValueKey('${wallet.kind.name}-${wallet.walletId}'),
            wallet: wallet,
            l: l,
            onTap: () async {
              await Navigator.of(context).pushNamed(
                RouteConstants.walletDetail,
                arguments: WalletDetailArgs(wallet.kind, wallet.walletId),
              );
              if (mounted) notifier.reload();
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
                  child: Text(l.text('wallets.loadMore')),
                ),
      ],
    );
  }
}

/// The Monthly / Flexible switch (same look as My requests).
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
