import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';

class MessMemberOut {
  const MessMemberOut({
    required this.customer,
    required this.food_type,
    required this.serviceType,
    required this.service_offered,
    required this.package_type,
    required this.start_date,
    required this.end_date,
    required this.total_coins,
    required this.is_carry_forward,
    required this.isExtendible,
    required this.extended_days,
    required this.carry_forward_points,
    this.memberId,
    this.memberName,
    this.memberPhone,
    this.coinsLeft,
    this.daysLeft,
    this.lastValidDay,
    this.joinedDate,
    this.status,
    this.foodTypeName,
    this.serviceOfferedName,
    this.serviceTypeName,
    this.packageTypeName,
    this.meals = const MealList(),
  });

  /// The code of the customer: the same in every row of one person (grouping only).
  final String customer;
  final int food_type;
  final int serviceType;
  final int service_offered;
  final int package_type;
  // Null until the first scan starts the wallet (nullable on the backend).
  final DateTime? start_date;
  final DateTime? end_date;
  final int? total_coins;
  final bool is_carry_forward;
  final bool isExtendible;
  final int extended_days;
  final int carry_forward_points;

  // Phase 10 owner-list fields (all optional: a missing key is null).
  /// The member row id.
  final String? memberId;
  final String? memberName;
  final String? memberPhone;

  /// The live wallet balance (same value as `total_coins`).
  final int? coinsLeft;

  /// Days left, inclusive of today, counted to [lastValidDay]; null when the wallet has
  /// no end date yet (not started) or cannot be read.
  final int? daysLeft;

  /// The wallet's expiry date (grace days included), else its end date.
  final DateTime? lastValidDay;

  /// The member row's join date; null when the server did not send it.
  final DateTime? joinedDate;

  /// The member's status: `active`, `frozen` or `expired`.
  final String? status;
  final String? foodTypeName;
  final String? serviceOfferedName;
  final String? serviceTypeName;
  final String? packageTypeName;

  /// The meals of the member (`meal_ids`, `meal_names`, `is_combo`); a combo has 2 or more
  /// (its `foodTypeName` then already reads "Lunch + Dinner").
  final MealList meals;

  factory MessMemberOut.fromJson(Map<String, dynamic> json) {
    return MessMemberOut(
      customer: json["customer"] as String,
      food_type: json["food_type_id"] as int,
      serviceType: json["service_type_id"] as int,
      service_offered: json["service_offered_id"] as int,
      package_type: json["package_type_id"] as int,
      start_date: _date(json["start_date"]),
      end_date: _date(json["end_date"]),
      total_coins: _int(json["total_coins"]),
      is_carry_forward: json["is_carry_forward"] == true,
      isExtendible: json["is_extendible"] == true,
      extended_days: _int(json["extended_days"]) ?? 0,
      carry_forward_points: _int(json["carry_forward_points"]) ?? 0,
      memberId: _text(json["member_id"]),
      memberName: _text(json["member_name"]),
      memberPhone: _text(json["member_phone"]),
      coinsLeft: _int(json["coins_left"]),
      daysLeft: _int(json["days_left"]),
      lastValidDay: _date(json["last_valid_day"]),
      joinedDate: _date(json["joined_date"]),
      status: _text(json["status"]),
      foodTypeName: _text(json["food_type_name"]),
      serviceOfferedName: _text(json["service_offered_name"]),
      serviceTypeName: _text(json["service_type_name"]),
      packageTypeName: _text(json["package_type_name"]),
      meals: MealList.fromJson(json),
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
