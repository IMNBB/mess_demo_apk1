class ServiceTiming {
  const ServiceTiming({
    required this.foodTypeId,
    required this.startTime,
    required this.endTime,
  });

  final int? foodTypeId;
  final String startTime;
  final String endTime;

  factory ServiceTiming.fromJson(Map<String, dynamic> json) {
    return ServiceTiming(
      foodTypeId: json['food_type_id'] as int?,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
    );
  }
}
