// Combo package (one wallet for 2 or more meals): the models the owner form and the
// customer screens share. Keys follow the backend schemas (specs/combo-package.md):
// `combo_configs` (owner mess), `combo_packages_config` (search), `meal_ids`,
// `meal_names`, `is_combo` (wallet, request and member rows).

List<int> _intList(Object? value) {
  return value is List
      ? value.whereType<num>().map((e) => e.toInt()).toList()
      : <int>[];
}

List<String> _stringList(Object? value) {
  return value is List ? value.whereType<String>().toList() : <String>[];
}

int? _int(Object? value) => value is num ? value.toInt() : null;

/// The meals of a wallet, request or member row. A single-meal row has one meal and
/// `isCombo` false; an older server sends none of the keys (everything stays empty).
class MealList {
  const MealList({this.ids = const [], this.names = const [], this.isCombo = false});

  final List<int> ids;
  final List<String> names;
  final bool isCombo;

  factory MealList.fromJson(Map<String, dynamic> json) {
    return MealList(
      ids: _intList(json['meal_ids']),
      names: _stringList(json['meal_names']),
      isCombo: json['is_combo'] == true,
    );
  }

  /// "Lunch + Dinner" for a combo (the single name for a single-meal row); null when the
  /// server sent no names.
  String? get label => names.isEmpty ? null : names.join(' + ');
}

/// "Lunch + Dinner": the meal names of a combo in the order given.
String comboMealsLabel(Iterable<String> names) => names.join(' + ');

/// One combo package of a mess as the server returns it (`combo_configs` of the owner's
/// mess, `combo_packages_config` of a search result).
class ComboPackage {
  const ComboPackage({
    this.monthlyConfigId,
    required this.packageTypeId,
    required this.mealIds,
    required this.monthlyCoins,
    required this.validityDays,
    required this.isCarryForward,
    required this.carryForwardPoints,
    required this.isExtendable,
    required this.extendedDays,
    required this.isActive,
  });

  /// What a request for this combo names (`monthly_config_id`, a code). Only the search
  /// answer sends it; the owner's and the admin's answers have none.
  final String? monthlyConfigId;
  final int packageTypeId;
  final List<int> mealIds;
  final int monthlyCoins;
  final int? validityDays;
  final bool isCarryForward;
  final int carryForwardPoints;
  final bool isExtendable;
  final int extendedDays;
  final bool isActive;

  factory ComboPackage.fromJson(Map<String, dynamic> json) {
    return ComboPackage(
      monthlyConfigId: json['monthly_config_id'] as String?,
      packageTypeId: _int(json['package_type_id']) ?? 0,
      mealIds: _intList(json['food_type_ids']),
      monthlyCoins: _int(json['monthly_coins']) ?? 0,
      validityDays: _int(json['validity_days']),
      isCarryForward: json['is_carry_forward'] == true,
      carryForwardPoints: _int(json['carry_forward_points']) ?? 0,
      isExtendable: json['is_extendable'] == true,
      extendedDays: _int(json['extended_days']) ?? 0,
      isActive: json['is_active'] != false,
    );
  }

  static List<ComboPackage> listFrom(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(ComboPackage.fromJson)
        .toList();
  }
}

/// A combo the owner is editing (add-mess draft, edit-mess). Built from a saved combo, from
/// the draft data or empty; [toJson] is one item of `combo_configs`.
class ComboConfigInput {
  ComboConfigInput({
    Set<int>? mealIds,
    this.coins = 30,
    this.validityDays = 30,
    this.carryForward = false,
    this.carryForwardPoints = 0,
    this.extendable = false,
    this.extendedDays = 0,
  }) : mealIds = mealIds ?? <int>{};

  final Set<int> mealIds;
  int coins;
  int validityDays;
  bool carryForward;
  int carryForwardPoints;
  bool extendable;
  int extendedDays;

  ComboConfigInput copy() => ComboConfigInput(
    mealIds: {...mealIds},
    coins: coins,
    validityDays: validityDays,
    carryForward: carryForward,
    carryForwardPoints: carryForwardPoints,
    extendable: extendable,
    extendedDays: extendedDays,
  );

  /// From a combo the server returned.
  factory ComboConfigInput.fromPackage(ComboPackage combo) {
    return ComboConfigInput(
      mealIds: combo.mealIds.toSet(),
      coins: combo.monthlyCoins,
      validityDays: combo.validityDays ?? 0,
      carryForward: combo.isCarryForward,
      carryForwardPoints: combo.carryForwardPoints,
      extendable: combo.isExtendable,
      extendedDays: combo.extendedDays,
    );
  }

  /// From a server combo (`combo_configs`) or the saved draft data (same keys).
  factory ComboConfigInput.fromJson(Map<String, dynamic> json) {
    return ComboConfigInput(
      mealIds: _intList(json['food_type_ids']).toSet(),
      coins: _int(json['monthly_coins']) ?? 0,
      validityDays: _int(json['validity_days']) ?? 0,
      carryForward: json['is_carry_forward'] == true,
      carryForwardPoints: _int(json['carry_forward_points']) ?? 0,
      extendable: json['is_extendable'] == true,
      extendedDays: _int(json['extended_days']) ?? 0,
    );
  }

  static List<ComboConfigInput> listFrom(Object? value) {
    if (value is! List) return <ComboConfigInput>[];
    return value
        .whereType<Map<String, dynamic>>()
        .map(ComboConfigInput.fromJson)
        .toList();
  }

  /// The meals in id order (the order the server lists them).
  List<int> get sortedMealIds => mealIds.toList()..sort();

  Map<String, dynamic> toJson(int monthlyPackageTypeId) {
    return {
      'package_type_id': monthlyPackageTypeId,
      'food_type_ids': sortedMealIds,
      'monthly_coins': coins,
      'validity_days': validityDays,
      'is_carry_forward': carryForward,
      'carry_forward_points': carryForward ? carryForwardPoints : 0,
      'is_extendable': extendable,
      'extended_days': extendable ? extendedDays : 0,
    };
  }
}

/// The client-side checks that mirror the server (meals at least 2, coins 1 to 100, days 1
/// to 100, extra days at most 15, carry points at most the coins). Returns the
/// localization key of the first problem, or null. The server stays the final check.
String? comboProblemKey(ComboConfigInput combo) {
  if (combo.mealIds.length < 2) return 'combo.err.meals';
  if (combo.coins < 1 || combo.coins > 100) return 'combo.err.coins';
  if (combo.validityDays < 1 || combo.validityDays > 100) {
    return 'combo.err.days';
  }
  if (combo.carryForward && combo.carryForwardPoints <= 0) {
    return 'addMess.validation.carryForwardRequired';
  }
  if (combo.carryForward && combo.carryForwardPoints > combo.coins) {
    return 'addMess.validation.carryForwardTooHigh';
  }
  if (combo.extendable && combo.extendedDays <= 0) {
    return 'addMess.validation.extendedDaysRequired';
  }
  if (combo.extendable && combo.extendedDays > 15) return 'combo.err.extra';
  return null;
}
