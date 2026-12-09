import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart'
    show formatDate;
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';

/// Green for Veg, red for Non-veg (the usual Indian food marks).
const Color menuVegColor = Color(0xFF1E9E4A);
const Color menuNonVegColor = Color(0xFFC62828);

/// The Veg / Non-veg mark: a coloured dot in a square of the same colour.
class VegDot extends StatelessWidget {
  const VegDot({super.key, required this.isVeg, this.size = 14});

  final bool isVeg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? menuVegColor : menuNonVegColor;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.45,
        height: size * 0.45,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// The items one per line with their mark; the names are shown exactly as typed.
class MenuItemsList extends StatelessWidget {
  const MenuItemsList({super.key, required this.items, required this.l});

  final List<MenuItem> items;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Semantics(
                    label: l.text(item.isVeg ? 'menu.veg' : 'menu.nonVeg'),
                    child: VegDot(isVeg: item.isVeg),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item.name)),
              ],
            ),
          ),
      ],
    );
  }
}

/// What a member sees for one date: 'Closed today' / 'Closed', 'Menu not added yet',
/// 'No menu set for ...' (a day change with no items) or the items.
class MenuDayBody extends StatelessWidget {
  const MenuDayBody({
    super.key,
    required this.day,
    required this.l,
    this.isToday = false,
  });

  final MenuDay day;
  final AppLocalizations l;

  /// Today's wording ('Closed today', 'No menu set for today').
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: AppColors.textMuted);
    switch (day.state) {
      case MenuState.closed:
        return Text(
          l.text(isToday ? 'menu.closedToday' : 'menu.closed'),
          style: const TextStyle(
            color: AppColors.danger,
            fontWeight: FontWeight.w700,
          ),
        );
      case MenuState.notAdded:
        return Text(l.text('menu.notAdded'), style: muted);
      case MenuState.items:
        if (day.items.isEmpty) {
          return Text(
            l.text(isToday ? 'menu.emptyToday' : 'menu.emptyDay'),
            style: muted,
          );
        }
        return MenuItemsList(items: day.items, l: l);
    }
  }
}

/// The small 'Changed' badge of a day change.
class MenuChangedBadge extends StatelessWidget {
  const MenuChangedBadge({super.key, required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        l.text('menu.changed'),
        style: const TextStyle(
          color: AppColors.amber,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// The translated weekday name of `monday` .. `sunday` (the app's `day.*` keys).
String menuWeekdayName(AppLocalizations l, String weekday) =>
    weekday.isEmpty ? '' : l.text('day.$weekday');

/// 'Today', 'Tomorrow' or 'Wednesday, 9 Dec 2026'. [index] is the position in the list of
/// 7 dates the server sends from today.
String menuDayLabel(AppLocalizations l, MenuDay day, int index) {
  if (index == 0) return l.text('menu.today');
  if (index == 1) return l.text('menu.tomorrow');
  final name = menuWeekdayName(l, day.weekday);
  final date = day.date == null ? day.menuDate : formatDate(day.date);
  return name.isEmpty ? date : '$name, $date';
}

/// 'Today's breakfast', 'Today's lunch', 'Tonight's dinner' or 'Today's {meal}'.
String menuTodayTitle(AppLocalizations l, String mealName) {
  final name = mealName.toLowerCase();
  if (name.contains('breakfast')) return l.text('menu.titleBreakfast');
  if (name.contains('lunch')) return l.text('menu.titleLunch');
  if (name.contains('dinner')) return l.text('menu.titleDinner');
  return l.text('menu.titleOther').replaceAll('{meal}', mealName);
}

/// A white rounded card like the other cards of the app.
class MenuPanel extends StatelessWidget {
  const MenuPanel({super.key, required this.child, this.margin});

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

/// The error text with a Retry button.
class MenuErrorPanel extends StatelessWidget {
  const MenuErrorPanel({
    super.key,
    required this.error,
    required this.l,
    required this.onRetry,
  });

  final Object error;
  final AppLocalizations l;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MenuPanel(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Text(apiErrorText(error, l), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(l.text('common.retry'))),
        ],
      ),
    );
  }
}
