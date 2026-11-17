/// Body of `POST /flexible_package_request/mess/{mess_id}/flexible_request`.
/// One request = ONE food type, one service offered, one service type, one package type.
class FlexiblePackageRequest {
  const FlexiblePackageRequest({
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    required this.noOfDaysRequested,
    required this.noOfCoinsRequested,
  });

  final int foodTypeId; // PositiveInt, never send 0
  final int serviceTypeId; // NonNegativeInt, 0 (Veg) is allowed
  final int serviceOfferedId; // PositiveInt
  final int packageTypeId; // must be 2 (Flexible)
  final int noOfDaysRequested; // 1-30, validate before calling toJson
  final int noOfCoinsRequested; // 1-15 and not more than the days

  Map<String, dynamic> toJson() => {
    'food_type_id': foodTypeId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
    'no_of_days_requested': noOfDaysRequested,
    'no_of_coins_requested': noOfCoinsRequested,
  };
}
