import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';
import 'package:mess_demo_apk1/features/menu/presentation/menu_edit_sheet.dart';
import 'package:mess_demo_apk1/features/menu/presentation/menu_widgets.dart';
import 'package:mess_demo_apk1/features/menu/provider/menu_providers.dart';

/// The owner's Menu editor (spec owner-menu section 6): meal chips (only the meals the
/// server returns), the weekly plan Monday to Sunday (an off day shows 'Closed'; tapping
/// a day opens the edit sheet) and 'Change for a day' for today to today + 6. Every save
/// or removal reads the whole menu again (`GET /messes/me/menu`).
class OwnerMenuScreen extends ConsumerStatefulWidget {
  const OwnerMenuScreen({super.key});

  @override
  ConsumerState<OwnerMenuScreen> createState() => _OwnerMenuScreenState();
}

class _OwnerMenuScreenState extends ConsumerState<OwnerMenuScreen> {
  /// The chosen meal chip; the first meal when null or no longer offered.
  int? _foodTypeId;

  /// A removal is running (the buttons are disabled meanwhile).
  bool _busy = false;

  Future<void> _refresh() async {
    ref.invalidate(ownerMenuProvider);
    try {
      await ref.read(ownerMenuProvider.future);
    } catch (_) {
      // The error state of the screen shows it.
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editWeekly(
    AppLocalizations l,
    OwnerMealMenu meal,
    WeeklySlot slot,
  ) async {
    final api = ref.read(menuApiProvider);
    final saved = await showMenuEditSheet(
      context,
      l: l,
      title: '${meal.foodTypeName} · ${menuWeekdayName(l, slot.weekday)}',
      initialItems: slot.items,
      onSave: (items) => api.saveWeekly(meal.foodTypeId, slot.weekday, items),
    );
    if (!saved || !mounted) return;
    ref.invalidate(ownerMenuProvider);
    _snack(l.text('menu.saved'));
  }

  Future<void> _editDay(
    AppLocalizations l,
    OwnerMealMenu meal,
    MenuDay day,
    int index,
  ) async {
    final api = ref.read(menuApiProvider);
    final saved = await showMenuEditSheet(
      context,
      l: l,
      title: '${meal.foodTypeName} · ${menuDayLabel(l, day, index)}',
      // Starts from what members see that day (the change, or the weekly plan).
      initialItems: day.items,
      onSave: (items) => api.saveDayChange(day.menuDate, meal.foodTypeId, items),
    );
    if (!saved || !mounted) return;
    ref.invalidate(ownerMenuProvider);
    _snack(l.text('menu.saved'));
  }

  /// 'Back to weekly' (a change on an open day) or 'Remove' (a change stored on a date
  /// that is now closed): both are `DELETE`, after a confirm dialog.
  Future<void> _removeChange(
    AppLocalizations l,
    OwnerMealMenu meal,
    MenuDay day, {
    required bool closedDay,
  }) async {
    final date = day.date == null ? day.menuDate : formatDate(day.date);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          l.text(closedDay ? 'menu.removeTitle' : 'menu.backToWeeklyTitle'),
        ),
        content: Text(
          l
              .text(closedDay ? 'menu.removeBody' : 'menu.backToWeeklyBody')
              .replaceAll('{date}', date)
              .replaceAll('{meal}', meal.foodTypeName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('menu.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l.text(closedDay ? 'menu.remove' : 'menu.backToWeekly'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(menuApiProvider)
          .removeDayChange(day.menuDate, meal.foodTypeId);
      if (!mounted) return;
      _snack(l.text('menu.removed'));
    } catch (error) {
      if (!mounted) return;
      _snack(apiErrorText(error, l));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        // Read again in both cases: after a 404 the list shows what is really stored.
        ref.invalidate(ownerMenuProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final menu = ref.watch(ownerMenuProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      showBackButton: true,
      onRefresh: _refresh,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.text('menu.title'),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            if (menu.isLoading && menu.hasValue) const LinearProgressIndicator(),
            menu.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.only(top: 40),
                child: MenuErrorPanel(
                  error: error,
                  l: l,
                  onRetry: () => ref.invalidate(ownerMenuProvider),
                ),
              ),
              data: (data) => _content(l, data),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l, OwnerMenu data) {
    if (data.meals.isEmpty) {
      return MenuPanel(
        child: Text(
          l.text('menu.noMeals'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    final meal = data.meals.firstWhere(
      (m) => m.foodTypeId == _foodTypeId,
      orElse: () => data.meals.first,
    );
    final titleStyle = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in data.meals)
              ChoiceChip(
                label: Text(option.foodTypeName),
                selected: option.foodTypeId == meal.foodTypeId,
                onSelected: (_) =>
                    setState(() => _foodTypeId = option.foodTypeId),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l.text('menu.weeklyTitle'), style: titleStyle),
        const SizedBox(height: 4),
        Text(
          l.text('menu.weeklyHint'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        for (final slot in meal.weekly) _weeklyTile(l, meal, slot),
        const SizedBox(height: 20),
        Text(l.text('menu.dayChangesTitle'), style: titleStyle),
        const SizedBox(height: 4),
        Text(
          l.text('menu.dayChangesHint'),
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < meal.days.length; i++)
          _dayTile(l, meal, meal.days[i], i),
      ],
    );
  }

  Widget _weeklyTile(AppLocalizations l, OwnerMealMenu meal, WeeklySlot slot) {
    const muted = TextStyle(color: AppColors.textMuted);
    final Widget body;
    if (slot.closed) {
      body = Text(
        l.text('menu.closed'),
        style: const TextStyle(
          color: AppColors.danger,
          fontWeight: FontWeight.w700,
        ),
      );
    } else if (slot.items.isEmpty) {
      body = Text(l.text('menu.noItems'), style: muted);
    } else {
      body = MenuItemsList(items: slot.items, l: l);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          // An off day cannot hold a weekly menu (the server refuses it).
          onTap: slot.closed || _busy
              ? null
              : () => _editWeekly(l, meal, slot),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    menuWeekdayName(l, slot.weekday),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(child: body),
                if (!slot.closed)
                  const Icon(Icons.edit_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayTile(
    AppLocalizations l,
    OwnerMealMenu meal,
    MenuDay day,
    int index,
  ) {
    final closed = day.state == MenuState.closed;
    final stored = day.storedDayChange;
    final dateText = day.date == null ? day.menuDate : formatDate(day.date);

    final Widget body;
    if (closed && stored != null) {
      body = Text(
        l.text('menu.closedStored'),
        style: const TextStyle(
          color: AppColors.danger,
          fontWeight: FontWeight.w700,
        ),
      );
    } else {
      body = MenuDayBody(day: day, l: l, isToday: index == 0);
    }

    final actions = <Widget>[
      if (closed && stored != null)
        TextButton(
          onPressed: _busy
              ? null
              : () => _removeChange(l, meal, day, closedDay: true),
          child: Text(
            l.text('menu.remove'),
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      if (!closed && day.isDayChange)
        TextButton(
          onPressed: _busy
              ? null
              : () => _removeChange(l, meal, day, closedDay: false),
          child: Text(l.text('menu.backToWeekly')),
        ),
      if (!closed)
        FilledButton.tonal(
          onPressed: _busy ? null : () => _editDay(l, meal, day, index),
          child: Text(l.text('menu.change')),
        ),
    ];

    return MenuPanel(
      margin: const EdgeInsets.only(bottom: 10),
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
              if (day.isDayChange && !closed) MenuChangedBadge(l: l),
            ],
          ),
          const SizedBox(height: 8),
          body,
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: actions,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
