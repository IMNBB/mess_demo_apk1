class FlexiblePackageConfigOut {
  final int packageTypeId;
  final bool isActive;
  final int foodTypeId;
  FlexiblePackageConfigOut({
    required this.packageTypeId,
    required this.isActive,
    required this.foodTypeId,
  });
  factory FlexiblePackageConfigOut.fromJson(Map<String, dynamic> j) =>
      FlexiblePackageConfigOut(
        packageTypeId: j['package_type_id'] as int,
        isActive: j['is_active'] as bool,
        foodTypeId: j['food_type_id'] as int,
      );
}
