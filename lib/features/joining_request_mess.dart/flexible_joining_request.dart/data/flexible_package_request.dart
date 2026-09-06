class FlexiblePackageRequest {
  const FlexiblePackageRequest({
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    required this.noOfDaysRequested,
    required this.noOfCoinsRequested,
  });

  final List<int> foodTypeId;
  final List<int> serviceTypeId;
  final List<int> serviceOfferedId;
  final int packageTypeId;
  final int noOfDaysRequested; // 1–30, validate before calling toJson
  final int noOfCoinsRequested; // 1–15, validate before calling toJson

  Map<String, dynamic> toJson() => {
    'food_type_id': foodTypeId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
    'no_of_days_requested': noOfDaysRequested,
    'no_of_coins_requested': noOfCoinsRequested,
  };
}
