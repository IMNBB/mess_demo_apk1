class FoodServiceType {
  const FoodServiceType({
    required this.foodServiceTypeId,
    required this.foodServiceTypeName,
  });

  final int foodServiceTypeId;
  final String foodServiceTypeName;

  factory FoodServiceType.fromJson(Map<String, dynamic> json) {
    return FoodServiceType(
      foodServiceTypeId: json['food_service_type_id'] as int,
      foodServiceTypeName: json['food_service_type_name'] as String,
    );
  }
}