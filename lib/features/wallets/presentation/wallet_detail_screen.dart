import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate, formatDateTime;
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart';
import 'package:mess_demo_apk1/features/menu/presentation/member_menu_sections.dart';
import 'package:mess_demo_apk1/features/menu/provider/menu_providers.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';
import 'package:mess_demo_apk1/features/wallets/presentation/wallet_widgets.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';

/// The route argument of the wallet detail screen: which wallet.
class WalletDetailArgs {
  const WalletDetailArgs(this.kind, this.walletId);

  final RequestKind kind;
  final String walletId;
}

/// One wallet in full: mess, meal, status, coins (left, used, granted with a progress
/// bar), dates, days left, carried coins, and the scan history (newest first, Load more).
/// Pull to refresh reloads both the wallet and its history.
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.args});

  final WalletDetailArgs args;

  WalletKey get _key => (args.kind, args.walletId);

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(walletRowProvider(_key));
    ref.invalidate(walletMenuProvider(_key));
    await ref.read(walletScansProvider(_key).notifier).reload();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final row = ref.watch(walletRowProvider(_key));

    return AppScaffold(
      showBackButton: true,
      onRefresh: () => _refresh(ref),
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.text('wallets.detailTitle'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            row.when(
              skipLoadingOnReload: true,
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      Text(apiErrorText(error, l), textAlign: TextAlign.center),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(walletRowProvider(_key)),
                        child: Text(l.text('common.retry')),
                      ),
                    ],
                  ),
                ),
              ),
              data: (wallet) {
                if (wallet == null) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text(
                        l.text('wallets.notFound'),
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WalletSummary(wallet: wallet, l: l),
                    const SizedBox(height: 24),
                    // The menu only exists for a live wallet (active or blocked).
                    if (wallet.status == 'active' || wallet.status == 'frozen')
                      WalletWeekMenuSection(walletKey: _key),
                    _ScanHistory(walletKey: _key, l: l),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletSummary extends StatelessWidget {
  const _WalletSummary({required this.wallet, required this.l});

  final MyWallet wallet;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const muted = TextStyle(color: AppColors.textMuted);
    final mealName = wallet.mealLabel;
    final timeLine = walletTimeLine(l, wallet);
    final startDate = wallet.startDate;
    final endDate = wallet.endDate;
    // Left of everything the wallet had (bought plus carried coins).
    final progress = wallet.coinsGranted > 0
        ? (wallet.coinsLeft / wallet.coinsGranted).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  walletMessName(l, wallet),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              WalletStatusPill(status: wallet.status, l: l),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(mealIconFor(mealName), size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mealName ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(walletDetailsLine(l, wallet), style: muted),
          const SizedBox(height: 16),
          Text(
            l.text('home.coinsLeft').replaceAll('{n}', '${wallet.coinsLeft}'),
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${l.text('wallets.coinsUsed').replaceAll('{n}', '${wallet.coinsUsed}')}'
            ' · '
            '${l.text('wallets.coinsTotal').replaceAll('{n}', '${wallet.coinsGranted}')}',
            style: muted,
          ),
          if (wallet.carriedForwardCoins > 0) ...[
            const SizedBox(height: 6),
            Text(
              l
                  .text('wallets.carriedIn')
                  .replaceAll('{n}', '${wallet.carriedForwardCoins}'),
              style: muted,
            ),
          ],
          if (wallet.carriedForwardToNext > 0) ...[
            const SizedBox(height: 6),
            Text(
              l
                  .text('wallets.carriedOut')
                  .replaceAll('{n}', '${wallet.carriedForwardToNext}'),
              style: muted,
            ),
          ],
          if (timeLine != null) ...[
            const SizedBox(height: 14),
            Text(timeLine, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
          if (startDate != null) ...[
            const SizedBox(height: 4),
            Text(
              l
                  .text('wallets.startDate')
                  .replaceAll('{date}', formatDate(startDate)),
              style: muted,
            ),
          ],
          if (endDate != null) ...[
            const SizedBox(height: 2),
            Text(
              l
                  .text('home.validTill')
                  .replaceAll('{date}', formatDate(endDate)),
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}

class _ScanHistory extends ConsumerWidget {
  const _ScanHistory({required this.walletKey, required this.l});

  final WalletKey walletKey;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletScansProvider(walletKey));
    final notifier = ref.read(walletScansProvider(walletKey).notifier);

    Widget body;
    if (state.loading && state.items.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (state.error != null && state.items.isEmpty) {
      body = Center(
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
    } else if (state.items.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            l.text('wallets.historyEmpty'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    } else {
      body = Column(
        children: [
          for (final scan in state.items) _ScanRow(scan: scan, l: l),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.text('wallets.historyTitle'),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (state.loading && state.items.isNotEmpty)
          const LinearProgressIndicator(),
        body,
      ],
    );
  }
}

class _ScanRow extends StatelessWidget {
  const _ScanRow({required this.scan, required this.l});

  final WalletScan scan;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final balance = scan.balanceAfter;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        children: [
          Icon(mealIconFor(scan.mealName), size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scan.mealName ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  formatDateTime(scan.scannedAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (balance != null) ...[
            const SizedBox(width: 8),
            Text(
              l.text('wallets.balanceAfter').replaceAll('{n}', '$balance'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}
