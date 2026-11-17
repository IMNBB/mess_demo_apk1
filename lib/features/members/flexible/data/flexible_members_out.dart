class MessFlexibleMemberOut {
  const MessFlexibleMemberOut({
    required this.user_id,
    required this.food_type,
    required this.serviceType,
    required this.service_offered,
    required this.start_date,
    required this.end_date,
    required this.total_coins,
  });

  final int user_id;
  final int food_type;
  final int serviceType;
  final int service_offered;
  final DateTime? start_date;
  final DateTime? end_date;
  final int? total_coins;

  factory MessFlexibleMemberOut.fromJson(Map<String, dynamic> json) {
    return MessFlexibleMemberOut(
      user_id: json["user_id"] as int,
      food_type: json["food_type_id"] as int,
      serviceType: json["service_type_id"] as int,
      service_offered: json["service_offered_id"] as int,
      start_date: _date(json["start_date"]),
      end_date: _date(json["end_date"]),
      total_coins: json["total_coins"] as int?,
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
