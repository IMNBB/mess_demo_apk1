import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_search/data/form_schedule.dart';
import 'package:mess_demo_apk1/features/customer_search/data/service_timing.dart';
import 'package:mess_demo_apk1/features/menu/presentation/owner_menu_card.dart';
import 'package:mess_demo_apk1/features/owner_shell/provider/owner_tab_provider.dart';
import 'package:mess_demo_apk1/features/owner_transactions/presentation/owner_transactions_card.dart';
import 'package:mess_demo_apk1/features/owner_status/data/scan_summary_api.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/owner_home_provider.dart';
import 'package:mess_demo_apk1/preferences/appprefs.dart';

/// The owner home, the first tab of the owner shell (it has no Scaffold of its own): the
/// greeting with the mess name, today's meals, the pending requests
/// shortcut and the support card. The old 7-tile grid is gone: Requests, Members and Mess
/// QR are tabs of the bar, the edit shortcuts live in the Settings tab.
///
/// Today's meals come from `GET /messes/me/scan-summary` (scans and active members per
/// meal) with the timings and off days of `GET /messes/me`; the pending requests banner
/// counts the owner's pending monthly and flexible requests.
class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(messDetailsFutureProvider);
    ref.invalidate(ownerScanSummaryProvider);
    ref.invalidate(ownerPendingRequestCountProvider);
    await Future.wait<void>([
      ref.read(messDetailsFutureProvider.future).then((_) {}, onError: (_) {}),
      ref.read(ownerScanSummaryProvider.future).then((_) {}, onError: (_) {}),
      ref
          .read(ownerPendingRequestCountProvider.future)
          .then((_) {}, onError: (_) {}),
    ]);
    // Errors are shown by the error states of the screen.
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = AppPreferences.instance;
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));

    // Coming back to Home (for example after deciding requests on the Requests tab)
    // loads today's numbers again.
    ref.listen<OwnerTab>(ownerTabProvider, (previous, next) {
      if (next == OwnerTab.home && previous != OwnerTab.home) {
        ref.invalidate(ownerScanSummaryProvider);
        ref.invalidate(ownerPendingRequestCountProvider);
      }
    });

    final firstName =
        prefs.readString(
          key: AppPreferences.keyFirstName,
          defaultValue: 'Owner',
        ) ??
        'Owner';

    final messAsync = ref.watch(messDetailsFutureProvider);

    return messAsync.when(
      // =========================
      // LOADING
      // =========================
      loading: () {
        return const AppScaffold(
          embedded: true,
          child: Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      },

      // =========================
      // ERROR
      // =========================
      error: (error, stackTrace) {
        return AppScaffold(
          embedded: true,
          onRefresh: () => _refresh(ref),
          child: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                Text(apiErrorText(error, l), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => ref.invalidate(messDetailsFutureProvider),
                  child: Text(l.text('common.retry')),
                ),
              ],
            ),
          ),
        );
      },

      // =========================
      // DATA
      // =========================
      data: (mess) {
        return AppScaffold(
          embedded: true,
          onRefresh: () => _refresh(ref),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =========================
                // HEADER
                // =========================
                _OwnerHeader(firstName: firstName, messName: mess.name),

                const SizedBox(height: 18),

                // =========================
                // TODAY MEALS
                // =========================
                Text(
                  l.text('ownerHome.todayMeals'),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),

                const SizedBox(height: 10),

                _TodayMealsSection(
                  timings: mess.timings,
                  offDays: mess.offDays,
                ),

                const SizedBox(height: 8),

                // =========================
                // PENDING REQUESTS
                // =========================
                const _PendingRequestsSection(),

                const SizedBox(height: 18),

                // =========================
                // MENU (opens the Menu editor)
                // =========================
                const OwnerMenuCard(),

                const SizedBox(height: 12),

                // COIN TRANSACTIONS (opens the scans of a day)
                const OwnerTransactionsCard(),

                const SizedBox(height: 18),

                // =========================
                // SUPPORT
                // =========================
                const _SupportCard(),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// OWNER HEADER
// ============================================================

class _OwnerHeader extends ConsumerWidget {
  const _OwnerHeader({required this.firstName, required this.messName});

  final String firstName;
  final String messName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.text('ownerNav.greeting').replaceAll('{name}', firstName),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                messName,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: l.text('ownerNav.settings'),
          onPressed: () =>
              ref.read(ownerTabProvider.notifier).state = OwnerTab.settings,
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
    );
  }
}

// ============================================================
// TODAY MEALS (scan summary + timings + off days)
// ============================================================

/// The simple status of one meal today, from its timing, its off days and the IST time.
enum _MealStatus { openNow, laterToday, closed, offToday }

const _weekdayNames = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// The current wall-clock time in India (UTC+05:30, no daylight saving), whatever the
/// device time zone is.
DateTime _nowIst() =>
    DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

/// Seconds since midnight of the server's `HH:MM:SS` (or `HH:MM`); null when unreadable.
int? _secondsOfDay(String value) {
  final parts = value.split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  final second = parts.length > 2 ? int.tryParse(parts[2].split('.').first) : 0;
  if (hour == null || minute == null || second == null) return null;
  return hour * 3600 + minute * 60 + second;
}

/// `08:00` from the server's `08:00:00`.
String _clock(String value) {
  final parts = value.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : value;
}

/// Same rules as the scan check of the server: an off day wins; the window includes its
/// start and end; an end before the start is a window that crosses midnight. Null when
/// the meal has no readable timing.
_MealStatus? _mealStatus({
  required int foodTypeId,
  required ServiceTiming? timing,
  required List<FoodSchedule> offDays,
  required DateTime nowIst,
}) {
  final today = _weekdayNames[nowIst.weekday - 1];
  final offToday = offDays.any(
    (off) => off.foodTypeId == foodTypeId && off.offDay.toLowerCase() == today,
  );
  if (offToday) return _MealStatus.offToday;
  if (timing == null) return null;

  final start = _secondsOfDay(timing.startTime);
  final end = _secondsOfDay(timing.endTime);
  if (start == null || end == null) return null;
  final now = nowIst.hour * 3600 + nowIst.minute * 60 + nowIst.second;

  if (start <= end) {
    if (now < start) return _MealStatus.laterToday;
    if (now <= end) return _MealStatus.openNow;
    return _MealStatus.closed;
  }
  // Crosses midnight: open from the start until midnight and from midnight to the end.
  if (now >= start || now <= end) return _MealStatus.openNow;
  return _MealStatus.laterToday;
}

String _statusKey(_MealStatus status) => switch (status) {
  _MealStatus.openNow => 'ownerHome.statusOpenNow',
  _MealStatus.laterToday => 'ownerHome.statusLaterToday',
  _MealStatus.closed => 'ownerHome.statusClosed',
  _MealStatus.offToday => 'ownerHome.statusOffToday',
};

IconData _mealIcon(String mealName) {
  final name = mealName.toLowerCase();
  if (name.contains('breakfast')) return Icons.free_breakfast_rounded;
  if (name.contains('lunch')) return Icons.lunch_dining_rounded;
  if (name.contains('dinner')) return Icons.dinner_dining_rounded;
  return Icons.restaurant_rounded;
}

class _TodayMealsSection extends ConsumerWidget {
  const _TodayMealsSection({required this.timings, required this.offDays});

  final List<ServiceTiming> timings;
  final List<FoodSchedule> offDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final summaryAsync = ref.watch(ownerScanSummaryProvider);

    return summaryAsync.when(
      loading: () => const _Panel(
        margin: EdgeInsets.only(bottom: 10),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, _) => _Panel(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            Text(apiErrorText(error, l), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(ownerScanSummaryProvider),
              child: Text(l.text('common.retry')),
            ),
          ],
        ),
      ),
      data: (summary) {
        if (summary.meals.isEmpty) {
          return _Panel(
            margin: const EdgeInsets.only(bottom: 10),
            child: Text(
              l.text('ownerHome.noMeals'),
              style: const TextStyle(color: AppColors.textMuted),
            ),
          );
        }

        final nowIst = _nowIst();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                l
                    .text('ownerHome.totalLine')
                    .replaceAll('{scans}', '${summary.totalScans}')
                    .replaceAll('{members}', '${summary.totalMembersActive}'),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final meal in summary.meals)
              _mealCard(meal, nowIst, l),
          ],
        );
      },
    );
  }

  Widget _mealCard(ScanSummaryMeal meal, DateTime nowIst, AppLocalizations l) {
    ServiceTiming? timing;
    for (final item in timings) {
      if (item.foodTypeId == meal.foodTypeId) {
        timing = item;
        break;
      }
    }
    final status = _mealStatus(
      foodTypeId: meal.foodTypeId,
      timing: timing,
      offDays: offDays,
      nowIst: nowIst,
    );

    return _TodayMealCard(
      icon: _mealIcon(meal.mealName),
      mealName: meal.mealName,
      countsLabel:
          '${l.text('ownerHome.mealScans').replaceAll('{count}', '${meal.scans}')}'
          ' | '
          '${l.text('ownerHome.mealMembers').replaceAll('{count}', '${meal.membersActive}')}',
      timeLabel: timing == null
          ? null
          : '${_clock(timing.startTime)} - ${_clock(timing.endTime)}',
      statusLabel: status == null ? null : l.text(_statusKey(status)),
      statusActive: status == _MealStatus.openNow,
    );
  }
}

// ============================================================
// TODAY MEAL CARD
// ============================================================

class _TodayMealCard extends StatelessWidget {
  const _TodayMealCard({
    required this.icon,
    required this.mealName,
    required this.countsLabel,
    required this.timeLabel,
    required this.statusLabel,
    required this.statusActive,
  });

  final IconData icon;
  final String mealName;
  final String countsLabel;

  /// Null when the mess has no timing for this meal (no time is invented).
  final String? timeLabel;

  /// Null when no status can be worked out (no timing and not off today).
  final String? statusLabel;
  final bool statusActive;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mealName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  countsLabel,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if (timeLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    timeLabel!,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),

          if (statusLabel != null)
            _StatusPill(label: statusLabel!, active: statusActive),
        ],
      ),
    );
  }
}

// ============================================================
// PENDING REQUESTS
// ============================================================

/// The pending requests banner: hidden while loading and when there is no pending
/// request; a small error row with Retry when the count could not be loaded.
class _PendingRequestsSection extends ConsumerWidget {
  const _PendingRequestsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final countAsync = ref.watch(ownerPendingRequestCountProvider);

    return countAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => _Panel(
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.text('ownerHome.pendingError'),
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.invalidate(ownerPendingRequestCountProvider),
              child: Text(l.text('common.retry')),
            ),
          ],
        ),
      ),
      data: (count) => count <= 0
          ? const SizedBox.shrink()
          : _PendingRequestsCard(requestCount: count),
    );
  }
}

class _PendingRequestsCard extends ConsumerWidget {
  const _PendingRequestsCard({required this.requestCount});

  final int requestCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final title = requestCount == 1
        ? l.text('ownerHome.pendingRequestsOne')
        : l
              .text('ownerHome.pendingRequests')
              .replaceAll('{count}', '$requestCount');
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        // The Requests tab of the owner shell.
        onTap: () =>
            ref.read(ownerTabProvider.notifier).state = OwnerTab.requests,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.text('ownerHome.pendingRequestsHint'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SUPPORT CARD
// ============================================================

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          const Icon(Icons.support_agent_rounded, color: AppColors.textMuted),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Need help?',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(onPressed: () {}, child: const Text('Call support')),
        ],
      ),
    );
  }
}

// ============================================================
// PANEL
// ============================================================

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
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

// ============================================================
// STATUS PILL
// ============================================================

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, this.active = true});

  final String label;

  /// Green for a meal open now; grey otherwise.
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.primarySoft : AppColors.border,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? AppColors.primary : AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
