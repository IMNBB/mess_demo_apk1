class FoodService {
  const FoodService({
    required this.foodTypeId,
    required this.foodTypeName,
  });

  final int foodTypeId;
  final String foodTypeName;

  factory FoodService.fromJson(Map<String, dynamic> json) {
    return FoodService(
      foodTypeId: json['food_type_id'] as int,
      foodTypeName: json['food_type_name'] as String,
    );
  }
}