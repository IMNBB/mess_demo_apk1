class MessMemberOut {
  const MessMemberOut({
    required this.user_id,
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
  });

  final int user_id;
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

  factory MessMemberOut.fromJson(Map<String, dynamic> json) {
    return MessMemberOut(
      user_id: json["user_id"] as int,
      food_type: json["food_type_id"] as int,
      serviceType: json["service_type_id"] as int,
      service_offered: json["service_offered_id"] as int,
      package_type: json["package_type_id"] as int,
      start_date: _date(json["start_date"]),
      end_date: _date(json["end_date"]),
      total_coins: json["total_coins"] as int?,
      is_carry_forward: json["is_carry_forward"] as bool,
      isExtendible: json["is_extendible"] as bool,
      extended_days: json["extended_days"] as int,
      carry_forward_points: json["carry_forward_points"] as int,
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
