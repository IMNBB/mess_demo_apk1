class FoodSchedule {
  const FoodSchedule({
    required this.foodTypeId,
    required this.offDay,
  });

  final int foodTypeId;
  final String offDay;

  factory FoodSchedule.fromJson(Map<String, dynamic> json) {
    return FoodSchedule(
      foodTypeId: json['food_type_id'] as int,
      offDay: json['off_day'] as String,
    );
  }
}