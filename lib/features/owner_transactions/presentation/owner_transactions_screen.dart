import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/owner_transactions/data/owner_transactions_api.dart';
import 'package:mess_demo_apk1/features/owner_transactions/provider/owner_transactions_provider.dart';

/// The owner's Coin transactions screen (pushed from the owner Home): the scans of one IST
/// day (Today, Yesterday or a picked date) with the day's summary on top, and a second tab
/// with the failed scans of that day.
class OwnerTransactionsScreen extends ConsumerWidget {
  const OwnerTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final date = ref.watch(ownerTxDateProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(l.text('ownerTx.title'))),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _DayChips(l: l, date: date),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _SummaryHeader(l: l, date: date),
            ),
            TabBar(
              labelColor: AppColors.primary,
              indicatorColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              tabs: [
                Tab(text: l.text('ownerTx.tabScans')),
                Tab(text: l.text('ownerTx.tabFailed')),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ScansTab(l: l, date: date),
                  _FailedScansTab(l: l, date: date),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DAY CHIPS
// ============================================================

class _DayChips extends ConsumerWidget {
  const _DayChips({required this.l, required this.date});

  final AppLocalizations l;
  final String date;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final today = parseDay(istDay()) ?? DateTime.now();
    var initial = parseDay(date) ?? today;
    if (initial.isAfter(today)) initial = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: today,
    );
    if (picked == null) return;
    ref.read(ownerTxDateProvider.notifier).state = formatDay(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = istDay();
    final yesterday = istDay(daysAgo: 1);
    final custom = date != today && date != yesterday;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l.text('ownerTx.today')),
            selected: date == today,
            onSelected: (_) =>
                ref.read(ownerTxDateProvider.notifier).state = today,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: Text(l.text('ownerTx.yesterday')),
            selected: date == yesterday,
            onSelected: (_) =>
                ref.read(ownerTxDateProvider.notifier).state = yesterday,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            avatar: const Icon(Icons.calendar_month_rounded, size: 18),
            label: Text(custom ? date : l.text('ownerTx.pickDate')),
            selected: custom,
            onSelected: (_) => _pick(context, ref),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUMMARY HEADER
// ============================================================

class _SummaryHeader extends ConsumerWidget {
  const _SummaryHeader({required this.l, required this.date});

  final AppLocalizations l;
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(ownerTxSummaryProvider(date));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: summaryAsync.when(
        loading: () => const Center(
          child: SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        error: (error, _) => Column(
          children: [
            Text(
              '${l.text('ownerTx.summaryError')}\n${apiErrorText(error, l)}',
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => ref.invalidate(ownerTxSummaryProvider(date)),
              child: Text(l.text('common.retry')),
            ),
          ],
        ),
        data: (summary) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l
                  .text('ownerTx.summaryTotal')
                  .replaceAll('{n}', '${summary.totalScans}'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            if (summary.meals.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final meal in summary.meals)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        '${meal.mealName}: ${meal.scans}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// TABS
// ============================================================

Future<void> _refreshDay(WidgetRef ref, String date, Future<void> reload) async {
  ref.invalidate(ownerTxSummaryProvider(date));
  await reload;
}

class _ScansTab extends ConsumerWidget {
  const _ScansTab({required this.l, required this.date});

  final AppLocalizations l;
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(ownerScansProvider(date));
    final notifier = ref.read(ownerScansProvider(date).notifier);

    return _PagedList<OwnerScan>(
      l: l,
      page: page,
      emptyText: l.text('ownerTx.empty'),
      onRefresh: () => _refreshDay(ref, date, notifier.reload()),
      onReload: notifier.reload,
      onLoadMore: notifier.loadMore,
      rowBuilder: (scan) => _ScanRow(l: l, scan: scan),
    );
  }
}

class _FailedScansTab extends ConsumerWidget {
  const _FailedScansTab({required this.l, required this.date});

  final AppLocalizations l;
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(ownerFailedScansProvider(date));
    final notifier = ref.read(ownerFailedScansProvider(date).notifier);

    return _PagedList<OwnerFailedScan>(
      l: l,
      page: page,
      emptyText: l.text('ownerTx.emptyFailed'),
      onRefresh: () => _refreshDay(ref, date, notifier.reload()),
      onReload: notifier.reload,
      onLoadMore: notifier.loadMore,
      rowBuilder: (scan) => _FailedScanRow(l: l, scan: scan),
    );
  }
}

/// Loading, error with Retry, empty, the rows and a Load more button; pull to refresh.
class _PagedList<T> extends StatelessWidget {
  const _PagedList({
    required this.l,
    required this.page,
    required this.emptyText,
    required this.onRefresh,
    required this.onReload,
    required this.onLoadMore,
    required this.rowBuilder,
  });

  final AppLocalizations l;
  final TxPage<T> page;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onReload;
  final Future<void> Function() onLoadMore;
  final Widget Function(T row) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (page.loading) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 60),
          Center(child: CircularProgressIndicator()),
        ],
      );
    } else if (page.error != null && page.items.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 30),
          Text(apiErrorText(page.error!, l), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: onReload,
              child: Text(l.text('common.retry')),
            ),
          ),
        ],
      );
    } else if (page.items.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 60),
          Center(
            child: Text(
              emptyText,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
        ],
      );
    } else {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          for (final row in page.items) rowBuilder(row),
          if (page.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                apiErrorText(page.error!, l),
                textAlign: TextAlign.center,
              ),
            ),
          if (page.hasMore)
            Center(
              child: page.loadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton(
                      onPressed: onLoadMore,
                      child: Text(l.text('ownerTx.loadMore')),
                    ),
            ),
        ],
      );
    }
    return RefreshIndicator(onRefresh: onRefresh, child: content);
  }
}

// ============================================================
// ROWS
// ============================================================

/// "9:05 pm" in India time from an instant; "-" when the server sent no time.
String _istTime(DateTime? instant, AppLocalizations l) {
  if (instant == null) return '-';
  final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  final minute = ist.minute.toString().padLeft(2, '0');
  final suffix = ist.hour < 12 ? l.text('ownerTx.am') : l.text('ownerTx.pm');
  return '$hour12:$minute $suffix';
}

class _RowPanel extends StatelessWidget {
  const _RowPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

class _ScanRow extends StatelessWidget {
  const _ScanRow({required this.l, required this.scan});

  final AppLocalizations l;
  final OwnerScan scan;

  @override
  Widget build(BuildContext context) {
    return _RowPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  scan.memberName ?? l.text('ownerTx.unknownMember'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _istTime(scan.scannedAt, l),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            scan.mealName ?? '-',
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l
                      .text('ownerTx.coinsTaken')
                      .replaceAll('{n}', '${scan.coinsDeducted}'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                l
                    .text('ownerTx.balanceAfter')
                    .replaceAll('{n}', '${scan.balanceAfter}'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FailedScanRow extends StatelessWidget {
  const _FailedScanRow({required this.l, required this.scan});

  final AppLocalizations l;
  final OwnerFailedScan scan;

  @override
  Widget build(BuildContext context) {
    return _RowPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  scan.memberName ?? l.text('ownerTx.unknownMember'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _istTime(scan.attemptedAt, l),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (scan.mealName != null) ...[
            const SizedBox(height: 4),
            Text(
              scan.mealName!,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            scan.reasonText ?? l.text('ownerTx.reasonUnknown'),
            style: const TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
