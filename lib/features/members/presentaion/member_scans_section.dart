import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/members/data/member_scans_api.dart';
import 'package:mess_demo_apk1/features/members/provider/member_scans_provider.dart';
import 'package:mess_demo_apk1/features/owner_transactions/provider/owner_transactions_provider.dart'
    show formatDay, istDay, parseDay;

/// The 'Coin transactions' section of the member detail screen: the member's scans
/// (time in India, date, meal, coins taken, balance after), newest first, with a day chip
/// row (Today / Yesterday / All / a picked date) and a Load more button.
class MemberScansSection extends ConsumerStatefulWidget {
  const MemberScansSection({
    super.key,
    required this.l,
    required this.isMonthly,
    required this.memberId,
  });

  final AppLocalizations l;
  final bool isMonthly;
  final String memberId;

  @override
  ConsumerState<MemberScansSection> createState() => _MemberScansSectionState();
}

class _MemberScansSectionState extends ConsumerState<MemberScansSection> {
  /// The chosen IST day `YYYY-MM-DD`; null = All (default).
  String? _date;

  AppLocalizations get l => widget.l;

  MemberScansKey get _key => MemberScansKey(
    isMonthly: widget.isMonthly,
    memberId: widget.memberId,
    date: _date,
  );

  Future<void> _pick() async {
    final today = parseDay(istDay()) ?? DateTime.now();
    var initial = (_date == null ? null : parseDay(_date!)) ?? today;
    if (initial.isAfter(today)) initial = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = formatDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(memberScansProvider(_key));
    final notifier = ref.read(memberScansProvider(_key).notifier);
    final today = istDay();
    final yesterday = istDay(daysAgo: 1);
    final custom = _date != null && _date != today && _date != yesterday;

    final Widget body;
    if (page.loading) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (page.error != null && page.items.isEmpty) {
      body = Column(
        children: [
          const SizedBox(height: 12),
          Text(apiErrorText(page.error!, l), textAlign: TextAlign.center),
          TextButton(
            onPressed: notifier.reload,
            child: Text(l.text('common.retry')),
          ),
        ],
      );
    } else if (page.items.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            l.text(_date == null ? 'ownerMembers.txEmpty' : 'ownerTx.empty'),
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    } else {
      body = Column(
        children: [
          for (final scan in page.items) _MemberScanRow(l: l, scan: scan),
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
                      onPressed: notifier.loadMore,
                      child: Text(l.text('ownerTx.loadMore')),
                    ),
            ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('ownerTx.title'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l.text('ownerTx.today')),
                  selected: _date == today,
                  onSelected: (_) => setState(() => _date = today),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l.text('ownerTx.yesterday')),
                  selected: _date == yesterday,
                  onSelected: (_) => setState(() => _date = yesterday),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l.text('ownerGroup.all')),
                  selected: _date == null,
                  onSelected: (_) => setState(() => _date = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: const Icon(Icons.calendar_month_rounded, size: 18),
                  label: Text(custom ? _date! : l.text('ownerTx.pickDate')),
                  selected: custom,
                  onSelected: (_) => _pick(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}

/// "9:05 pm" in India time from an instant; "-" when the server sent no time.
String _istTime(DateTime? instant, AppLocalizations l) {
  if (instant == null) return '-';
  final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  final minute = ist.minute.toString().padLeft(2, '0');
  final suffix = ist.hour < 12 ? l.text('ownerTx.am') : l.text('ownerTx.pm');
  return '$hour12:$minute $suffix';
}

/// "05/03/2026" from the server's `YYYY-MM-DD` day; the text as sent when unreadable.
String _dayText(String? day) {
  if (day == null) return '-';
  final parsed = parseDay(day);
  if (parsed == null) return day;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(parsed.day)}/${two(parsed.month)}/${parsed.year}';
}

class _MemberScanRow extends StatelessWidget {
  const _MemberScanRow({required this.l, required this.scan});

  final AppLocalizations l;
  final MemberScan scan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  scan.mealName ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_istTime(scan.scannedAt, l)} · ${_dayText(scan.scanDate)}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l
                      .text('ownerTx.coinsTaken')
                      .replaceAll('{n}', '${scan.coinsDeducted}'),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              Text(
                l
                    .text('ownerTx.balanceAfter')
                    .replaceAll('{n}', '${scan.balanceAfter}'),
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
