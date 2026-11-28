/// Body of `POST /flexible_package_request/mess/{mess_id}/flexible_request`.
/// One request = ONE food type, one service offered, one service type, one package type.
class FlexiblePackageRequest {
  const FlexiblePackageRequest({
    required this.foodTypeId,
    required this.serviceTypeId,
    required this.serviceOfferedId,
    required this.packageTypeId,
    required this.noOfDaysRequested,
  });

  final int foodTypeId; // PositiveInt, never send 0
  final int serviceTypeId; // NonNegativeInt, 0 (Veg) is allowed
  final int serviceOfferedId; // PositiveInt
  final int packageTypeId; // must be 2 (Flexible)
  final int noOfDaysRequested; // 1-15, validate before calling toJson (the server sets coins = days)

  Map<String, dynamic> toJson() => {
    'food_type_id': foodTypeId,
    'service_type_id': serviceTypeId,
    'service_offered_id': serviceOfferedId,
    'package_type_id': packageTypeId,
    'no_of_days_requested': noOfDaysRequested,
  };
}
