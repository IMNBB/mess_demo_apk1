class MonthlyPackageRequest {
  const MonthlyPackageRequest({
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
  });

  final List<int> foodTypeId; // PositiveInt — never send 0
  final List<int> serviceTypeId; // NonNegativeInt — 0 allowed
  final List<int> serviceOfferedId;
  final int packageTypeId;

  Map<String, dynamic> toJson() => {
    'food_type_id': foodTypeId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
  };
}
