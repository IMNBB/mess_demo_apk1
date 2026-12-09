/// The owner menu models (backend `app/features/menu/schemas.py`, spec owner-menu
/// sections 3 and 5). Every reader is lenient: a missing or odd field becomes an empty
/// value instead of a crash, so an older or newer server never breaks the screen.
library;

/// At most 15 items per slot (spec 3.1).
const int menuMaxItems = 15;

/// An item name is 1 to 60 characters after trimming (spec 3.1). The server counts
/// Unicode code points (Python `len`), so the app counts `runes`, not graphemes.
const int menuMaxNameLength = 60;

/// The weekdays in the server's spelling, Monday first.
const List<String> menuWeekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// What a member sees for one date and meal (spec 3.2).
enum MenuState {
  /// The meal is off that day: 'Closed today'.
  closed,

  /// A day change or the weekly plan decides the date (the list may be empty for a day
  /// change: 'No menu set for today').
  items,

  /// Nothing set: 'Menu not added yet'.
  notAdded;

  static MenuState parse(Object? value) => switch (value) {
    'closed' => MenuState.closed,
    'items' => MenuState.items,
    _ => MenuState.notAdded,
  };
}

String _string(Object? value) => value is String ? value : '';

int _int(Object? value) => value is num ? value.toInt() : 0;

bool _bool(Object? value) => value == true;

List<Map<String, dynamic>> _maps(Object? value) => value is List
    ? value.whereType<Map<String, dynamic>>().toList()
    : const <Map<String, dynamic>>[];

/// `YYYY-MM-DD` read as a calendar date (no time zone shift).
DateTime? _date(String value) {
  final parsed = DateTime.tryParse(value);
  return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
}

/// One menu item: its name exactly as the owner typed it (trimmed by the server) and
/// its mark (true = Veg, false = Non-veg).
class MenuItem {
  const MenuItem({required this.name, required this.isVeg});

  final String name;
  final bool isVeg;

  factory MenuItem.fromJson(Map<String, dynamic> json) =>
      MenuItem(name: _string(json['name']), isVeg: _bool(json['is_veg']));

  Map<String, dynamic> toJson() => {'name': name, 'is_veg': isVeg};

  static List<MenuItem> listFrom(Object? value) =>
      _maps(value).map(MenuItem.fromJson).toList();
}

/// One date of a meal (member reads and the owner's 'Change for a day' list).
class MenuDay {
  const MenuDay({
    required this.menuDate,
    required this.date,
    required this.weekday,
    required this.state,
    required this.isDayChange,
    required this.items,
    this.storedDayChange,
  });

  /// The date exactly as the server sent it (`YYYY-MM-DD`); used in the owner paths.
  final String menuDate;

  /// [menuDate] as a calendar date; null when unreadable.
  final DateTime? date;

  /// `monday` .. `sunday`.
  final String weekday;
  final MenuState state;
  final bool isDayChange;
  final List<MenuItem> items;

  /// Owner read only: the items of a day change still stored on a date that is now an
  /// off day (so the owner can remove it); null otherwise.
  final List<MenuItem>? storedDayChange;

  factory MenuDay.fromJson(Map<String, dynamic> json) {
    final menuDate = _string(json['menu_date']);
    final stored = json['stored_day_change'];
    return MenuDay(
      menuDate: menuDate,
      date: _date(menuDate),
      weekday: _string(json['weekday']).toLowerCase(),
      state: MenuState.parse(json['state']),
      isDayChange: _bool(json['is_day_change']),
      items: MenuItem.listFrom(json['items']),
      storedDayChange: stored is Map<String, dynamic>
          ? MenuItem.listFrom(stored['items'])
          : null,
    );
  }
}

/// One weekday of the owner's weekly plan. [closed] is true on an off day of the meal
/// (then [items] is empty; stored items come back when the off day is removed).
class WeeklySlot {
  const WeeklySlot({
    required this.weekday,
    required this.closed,
    required this.items,
  });

  final String weekday;
  final bool closed;
  final List<MenuItem> items;

  factory WeeklySlot.fromJson(Map<String, dynamic> json) => WeeklySlot(
    weekday: _string(json['weekday']).toLowerCase(),
    closed: _bool(json['closed']),
    items: MenuItem.listFrom(json['items']),
  );
}

/// One offered meal in the owner read: the 7 weekdays (Monday first) and the 7 dates
/// from today.
class OwnerMealMenu {
  const OwnerMealMenu({
    required this.foodTypeId,
    required this.foodTypeName,
    required this.weekly,
    required this.days,
  });

  final int foodTypeId;
  final String foodTypeName;
  final List<WeeklySlot> weekly;
  final List<MenuDay> days;

  factory OwnerMealMenu.fromJson(Map<String, dynamic> json) => OwnerMealMenu(
    foodTypeId: _int(json['food_type_id']),
    foodTypeName: _string(json['food_type_name']),
    weekly: _maps(json['weekly']).map(WeeklySlot.fromJson).toList(),
    days: _maps(json['days']).map(MenuDay.fromJson).toList(),
  );
}

/// `GET /messes/me/menu`.
class OwnerMenu {
  const OwnerMenu({required this.today, required this.meals});

  /// Today in India (IST) as the server sees it (`YYYY-MM-DD`).
  final String today;
  final List<OwnerMealMenu> meals;

  factory OwnerMenu.fromJson(Map<String, dynamic> json) => OwnerMenu(
    today: _string(json['today']),
    meals: _maps(json['meals']).map(OwnerMealMenu.fromJson).toList(),
  );
}

/// One entry of `GET /customers/menu/today`: one (mess, meal) of a live wallet.
class MemberTodayMenu {
  const MemberTodayMenu({
    required this.messName,
    required this.foodTypeId,
    required this.foodTypeName,
    required this.day,
  });

  final String messName;
  final int foodTypeId;
  final String foodTypeName;

  /// Today's date, state and items.
  final MenuDay day;

  factory MemberTodayMenu.fromJson(Map<String, dynamic> json) =>
      MemberTodayMenu(
        messName: _string(json['mess_name']),
        foodTypeId: _int(json['food_type_id']),
        foodTypeName: _string(json['food_type_name']),
        day: MenuDay.fromJson(json),
      );
}

/// One meal of a wallet's week.
class MemberMealWeek {
  const MemberMealWeek({
    required this.foodTypeId,
    required this.foodTypeName,
    required this.days,
  });

  final int foodTypeId;
  final String foodTypeName;
  final List<MenuDay> days;

  factory MemberMealWeek.fromJson(Map<String, dynamic> json) => MemberMealWeek(
    foodTypeId: _int(json['food_type_id']),
    foodTypeName: _string(json['food_type_name']),
    days: _maps(json['days']).map(MenuDay.fromJson).toList(),
  );
}

/// `GET /customers/{monthly|flexible}-wallets/{wallet_id}/menu`: the 7 days from today
/// for every meal of the wallet. The wallet and mess ids are not kept (the screen
/// already has them; they may become encrypted codes with security S2).
class MemberWalletMenu {
  const MemberWalletMenu({required this.messName, required this.meals});

  final String messName;
  final List<MemberMealWeek> meals;

  factory MemberWalletMenu.fromJson(Map<String, dynamic> json) =>
      MemberWalletMenu(
        messName: _string(json['mess_name']),
        meals: _maps(json['meals']).map(MemberMealWeek.fromJson).toList(),
      );
}
