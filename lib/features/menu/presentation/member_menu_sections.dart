import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/customer_requests/presentation/request_card.dart'
    show mealIconFor;
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';
import 'package:mess_demo_apk1/features/menu/presentation/menu_widgets.dart';
import 'package:mess_demo_apk1/features/menu/provider/menu_providers.dart';
import 'package:mess_demo_apk1/features/wallets/provider/my_wallets_provider.dart';

/// Open/closed state of the member's menu sections for the app session (collapsed by
/// default). Not autoDispose, so switching tabs or coming back keeps it.
/// Key: `'<mess name>|<meal id>'` for a home card.
final memberTodayMenuOpenProvider = StateProvider.family<bool, String>(
  (ref, key) => false,
);

/// Open/closed state of 'This week's menu' of one wallet (not autoDispose).
final walletWeekMenuOpenProvider = StateProvider.family<bool, WalletKey>(
  (ref, key) => false,
);

/// The tappable collapsible card: the whole header row toggles, the arrow rotates and the
/// body animates its height. [preview] shows under the title only while collapsed.
class _MenuCollapsible extends StatelessWidget {
  const _MenuCollapsible({
    required this.l,
    required this.open,
    required this.onToggle,
    required this.header,
    required this.body,
    this.preview,
    this.bodyInside = true,
  });

  final AppLocalizations l;
  final bool open;
  final VoidCallback onToggle;
  final Widget header;
  final Widget body;
  final String? preview;

  /// True: the body sits inside the card under the header; false: below the card.
  final bool bodyInside;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: const BorderSide(color: AppColors.border),
    );
    final headerRow = Semantics(
      button: true,
      expanded: open,
      label: l.text(open ? 'menu.hideMenu' : 'menu.showMenu'),
      excludeSemantics: false,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    header,
                    if (!open && preview != null && preview!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          preview!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final animatedBody = AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: open
          ? Padding(
              padding: bodyInside
                  ? const EdgeInsets.fromLTRB(14, 0, 14, 14)
                  : const EdgeInsets.only(top: 8),
              child: SizedBox(width: double.infinity, child: body),
            )
          : const SizedBox(width: double.infinity),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: bodyInside
          ? Material(
              color: AppColors.card,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [headerRow, animatedBody],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: AppColors.card,
                  shape: shape,
                  clipBehavior: Clip.antiAlias,
                  child: headerRow,
                ),
                animatedBody,
              ],
            ),
    );
  }
}

/// One-line collapsed preview of a day: the first 2 items and '+N more', or the state.
String _dayPreview(AppLocalizations l, MenuDay day, {required bool isToday}) {
  switch (day.state) {
    case MenuState.closed:
      return l.text(isToday ? 'menu.closedToday' : 'menu.closed');
    case MenuState.notAdded:
      return l.text('menu.notAdded');
    case MenuState.items:
      if (day.items.isEmpty) {
        return l.text(isToday ? 'menu.emptyToday' : 'menu.emptyDay');
      }
      final names = day.items.take(2).map((i) => i.name).join(', ');
      final more = day.items.length - 2;
      if (more <= 0) return names;
      return '$names ${l.text('menu.moreCount').replaceAll('{n}', '$more')}';
  }
}

/// 'Today's menu' on the customer home: one card per (mess, meal) of the live wallets
/// (`GET /customers/menu/today`). Nothing is shown when the list is empty (no live
/// wallet); an error shows a small panel with Retry.
class MemberTodayMenuSection extends ConsumerWidget {
  const MemberTodayMenuSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final today = ref.watch(memberTodayMenuProvider);
    final title = Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        l.text('menu.todayTitle'),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    return today.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          MenuErrorPanel(
            error: error,
            l: l,
            onRetry: () => ref.invalidate(memberTodayMenuProvider),
          ),
        ],
      ),
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            for (final entry in entries)
              _TodayCard(
                key: ValueKey('${entry.messName}|${entry.foodTypeId}'),
                entry: entry,
                l: l,
              ),
          ],
        );
      },
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard({super.key, required this.entry, required this.l});

  final MemberTodayMenu entry;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateKey = '${entry.messName}|${entry.foodTypeId}';
    final open = ref.watch(memberTodayMenuOpenProvider(stateKey));
    return _MenuCollapsible(
      l: l,
      open: open,
      onToggle: () =>
          ref.read(memberTodayMenuOpenProvider(stateKey).notifier).state =
              !open,
      preview: _dayPreview(l, entry.day, isToday: true),
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            mealIconFor(entry.foodTypeName),
            size: 22,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menuTodayTitle(l, entry.foodTypeName),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (entry.messName.isNotEmpty)
                  Text(
                    entry.messName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
          if (entry.day.isDayChange && entry.day.state == MenuState.items)
            MenuChangedBadge(l: l),
        ],
      ),
      body: MenuDayBody(day: entry.day, l: l, isToday: true),
    );
  }
}

/// 'This week's menu' on the wallet detail: the 7 days from today for the wallet's
/// meal(s). Hidden when the server answers 404 (the wallet is not live).
class WalletWeekMenuSection extends ConsumerWidget {
  const WalletWeekMenuSection({super.key, required this.walletKey});

  final WalletKey walletKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final week = ref.watch(walletMenuProvider(walletKey));
    final title = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        l.text('menu.weekTitle'),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    return week.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            MenuErrorPanel(
              error: error,
              l: l,
              onRetry: () => ref.invalidate(walletMenuProvider(walletKey)),
            ),
          ],
        ),
      ),
      data: (menu) {
        if (menu == null || menu.meals.isEmpty) {
          return const SizedBox.shrink();
        }
        final showMealName = menu.meals.length > 1;
        final open = ref.watch(walletWeekMenuOpenProvider(walletKey));
        final firstDays = menu.meals.first.days;
        return _MenuCollapsible(
          l: l,
          open: open,
          bodyInside: false,
          onToggle: () =>
              ref.read(walletWeekMenuOpenProvider(walletKey).notifier).state =
                  !open,
          preview: showMealName || firstDays.isEmpty
              ? null
              : _dayPreview(l, firstDays.first, isToday: true),
          header: Text(
            l.text('menu.weekTitle'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final meal in menu.meals) ...[
                if (showMealName)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          mealIconFor(meal.foodTypeName),
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          meal.foodTypeName,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                for (var i = 0; i < meal.days.length; i++)
                  _WeekDayRow(day: meal.days[i], index: i, l: l),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _WeekDayRow extends StatelessWidget {
  const _WeekDayRow({required this.day, required this.index, required this.l});

  final MenuDay day;
  final int index;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final dateText = day.date == null ? day.menuDate : formatDate(day.date);
    return MenuPanel(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menuDayLabel(l, day, index),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    if (index < 2)
                      Text(
                        dateText,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (day.isDayChange && day.state == MenuState.items)
                MenuChangedBadge(l: l),
            ],
          ),
          const SizedBox(height: 6),
          MenuDayBody(day: day, l: l, isToday: index == 0),
        ],
      ),
    );
  }
}
